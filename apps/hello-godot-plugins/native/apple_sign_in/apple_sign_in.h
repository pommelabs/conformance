// A Godot iOS plugin for Sign in with Apple, written for hello-godot-plugins
// in the shape of Godot's official iOS plugins: a singleton Object the game
// reaches with Engine.get_singleton("AppleSignIn").

#pragma once

#include "core/object/class_db.h"
#include "core/object/object.h"

#ifdef __OBJC__
@class GodotAppleSignInDelegate;
#else
typedef void GodotAppleSignInDelegate;
#endif

class AppleSignIn : public Object {
	GDCLASS(AppleSignIn, Object);

	static AppleSignIn *singleton;
	GodotAppleSignInDelegate *delegate = nullptr;

protected:
	static void _bind_methods();

public:
	static AppleSignIn *get_singleton();

	bool is_available() const;
	// Shows the system sheet; emits "completed" with a Dictionary: "result"
	// is "ok" (with "user", "email", "full_name", "identity_token") or
	// "error" (with "code" and "message").
	Error sign_in();
	// Emits "credential_state" with the user ID and "authorized", "revoked",
	// "not_found", "transferred" or "error".
	void check_credential_state(const String &p_user_id);

	void _complete(const Dictionary &p_result);
	void _credential_state(const String &p_user_id, const String &p_state);

	AppleSignIn();
	~AppleSignIn();
};
