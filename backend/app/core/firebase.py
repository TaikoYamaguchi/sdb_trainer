"""One Firebase boundary; disposable baseline never opens provider credentials."""
from test_safety import test_mode, require_test_target

if test_mode():
    require_test_target()

    def send_message(message):
        raise RuntimeError("G0: Firebase sends disabled in disposable baseline")
else:
    import firebase_admin
    from firebase_admin import credentials, messaging
    credential = credentials.Certificate("./app/core/serviceAccountKey.json")
    firebase_admin.initialize_app(credential)

    def send_message(message):
        return messaging.send(message)
