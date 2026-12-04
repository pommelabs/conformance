// Entry points named in apple_sign_in.gdip, which Godot's exported app calls
// at startup and shutdown.

#include "apple_sign_in.h"

#include "core/config/engine.h"

static AppleSignIn *apple_sign_in = nullptr;

void register_apple_sign_in_types() {
	apple_sign_in = memnew(AppleSignIn);
	Engine::get_singleton()->add_singleton(Engine::Singleton("AppleSignIn", apple_sign_in));
}

void unregister_apple_sign_in_types() {
	if (apple_sign_in) {
		memdelete(apple_sign_in);
	}
}
