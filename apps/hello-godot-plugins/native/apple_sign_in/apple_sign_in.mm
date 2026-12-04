#include "apple_sign_in.h"

#import <AuthenticationServices/AuthenticationServices.h>
#import <UIKit/UIKit.h>

AppleSignIn *AppleSignIn::singleton = nullptr;

static String to_string(NSString *p_string) {
	return p_string ? String::utf8([p_string UTF8String]) : String();
}

static String data_to_string(NSData *p_data) {
	if (!p_data) {
		return String();
	}
	NSString *s = [[NSString alloc] initWithData:p_data encoding:NSUTF8StringEncoding];
	return to_string(s);
}

@interface GodotAppleSignInDelegate : NSObject <ASAuthorizationControllerDelegate, ASAuthorizationControllerPresentationContextProviding>
@end

@implementation GodotAppleSignInDelegate

- (void)authorizationController:(ASAuthorizationController *)controller didCompleteWithAuthorization:(ASAuthorization *)authorization {
	Dictionary result;
	if (![authorization.credential isKindOfClass:[ASAuthorizationAppleIDCredential class]]) {
		result["result"] = "error";
		result["code"] = 0;
		result["message"] = "unexpected credential type";
		AppleSignIn::get_singleton()->_complete(result);
		return;
	}
	ASAuthorizationAppleIDCredential *credential = (ASAuthorizationAppleIDCredential *)authorization.credential;
	result["result"] = "ok";
	result["user"] = to_string(credential.user);
	result["email"] = to_string(credential.email);
	if (credential.fullName) {
		NSString *name = [NSPersonNameComponentsFormatter localizedStringFromPersonNameComponents:credential.fullName
																							style:NSPersonNameComponentsFormatterStyleDefault
																						  options:0];
		result["full_name"] = to_string(name);
	}
	result["identity_token"] = data_to_string(credential.identityToken);
	result["authorization_code"] = data_to_string(credential.authorizationCode);
	result["real_user"] = credential.realUserStatus == ASUserDetectionStatusLikelyReal;
	AppleSignIn::get_singleton()->_complete(result);
}

- (void)authorizationController:(ASAuthorizationController *)controller didCompleteWithError:(NSError *)error {
	Dictionary result;
	result["result"] = error.code == ASAuthorizationErrorCanceled ? "cancelled" : "error";
	result["code"] = (int64_t)error.code;
	result["message"] = to_string(error.localizedDescription);
	AppleSignIn::get_singleton()->_complete(result);
}

- (ASPresentationAnchor)presentationAnchorForAuthorizationController:(ASAuthorizationController *)controller {
	for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
		if (![scene isKindOfClass:[UIWindowScene class]]) {
			continue;
		}
		for (UIWindow *window in ((UIWindowScene *)scene).windows) {
			if (window.isKeyWindow) {
				return window;
			}
		}
	}
	return [[UIWindow alloc] init];
}

@end

AppleSignIn *AppleSignIn::get_singleton() {
	return singleton;
}

bool AppleSignIn::is_available() const {
	return NSClassFromString(@"ASAuthorizationAppleIDProvider") != nil;
}

Error AppleSignIn::sign_in() {
	ERR_FAIL_COND_V(!is_available(), ERR_UNAVAILABLE);
	ASAuthorizationAppleIDProvider *provider = [[ASAuthorizationAppleIDProvider alloc] init];
	ASAuthorizationAppleIDRequest *request = [provider createRequest];
	request.requestedScopes = @[ ASAuthorizationScopeFullName, ASAuthorizationScopeEmail ];
	ASAuthorizationController *controller = [[ASAuthorizationController alloc] initWithAuthorizationRequests:@[ request ]];
	controller.delegate = delegate;
	controller.presentationContextProvider = delegate;
	[controller performRequests];
	return OK;
}

void AppleSignIn::check_credential_state(const String &p_user_id) {
	ASAuthorizationAppleIDProvider *provider = [[ASAuthorizationAppleIDProvider alloc] init];
	NSString *user = [NSString stringWithUTF8String:p_user_id.utf8().get_data()];
	String user_id = p_user_id;
	[provider getCredentialStateForUserID:user
							   completion:^(ASAuthorizationAppleIDProviderCredentialState state, NSError *error) {
								   String name;
								   switch (state) {
									   case ASAuthorizationAppleIDProviderCredentialAuthorized:
										   name = "authorized";
										   break;
									   case ASAuthorizationAppleIDProviderCredentialRevoked:
										   name = "revoked";
										   break;
									   case ASAuthorizationAppleIDProviderCredentialNotFound:
										   name = "not_found";
										   break;
									   case ASAuthorizationAppleIDProviderCredentialTransferred:
										   name = "transferred";
										   break;
								   }
								   if (error) {
									   name = "error";
								   }
								   AppleSignIn::get_singleton()->_credential_state(user_id, name);
							   }];
}

// Apple calls back on its own queue; signals go out on Godot's main loop.
void AppleSignIn::_complete(const Dictionary &p_result) {
	call_deferred("emit_signal", "completed", p_result);
}

void AppleSignIn::_credential_state(const String &p_user_id, const String &p_state) {
	call_deferred("emit_signal", "credential_state", p_user_id, p_state);
}

void AppleSignIn::_bind_methods() {
	ClassDB::bind_method(D_METHOD("is_available"), &AppleSignIn::is_available);
	ClassDB::bind_method(D_METHOD("sign_in"), &AppleSignIn::sign_in);
	ClassDB::bind_method(D_METHOD("check_credential_state", "user_id"), &AppleSignIn::check_credential_state);
	ADD_SIGNAL(MethodInfo("completed", PropertyInfo(Variant::DICTIONARY, "result")));
	ADD_SIGNAL(MethodInfo("credential_state", PropertyInfo(Variant::STRING, "user_id"), PropertyInfo(Variant::STRING, "state")));
}

AppleSignIn::AppleSignIn() {
	ERR_FAIL_COND(singleton != nullptr);
	singleton = this;
	delegate = [[GodotAppleSignInDelegate alloc] init];
}

AppleSignIn::~AppleSignIn() {
	if (singleton == this) {
		singleton = nullptr;
	}
	delegate = nil;
}
