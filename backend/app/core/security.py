import jwt
from fastapi.security import OAuth2PasswordBearer
from passlib.context import CryptContext
from passlib.hash import bcrypt
from passlib.exc import NullPasswordError
from passlib.utils.handlers import validate_secret
from datetime import datetime, timedelta

oauth2_scheme = OAuth2PasswordBearer(tokenUrl="/api/token")

pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")

SECRET_KEY = "cksdnr0809!"
ALGORITHM = "HS256"
ACCESS_TOKEN_EXPIRE_MINUTES = 43200000


def bcrypt_input(password: str) -> bytes:
    # bcrypt 4 used the first 72 UTF-8 bytes. Keep the legacy digest while
    # applying Passlib's original safeguards to the entire password first.
    encoded = password.encode("utf-8")
    validate_secret(encoded)
    if b"\x00" in encoded:
        raise NullPasswordError(bcrypt)
    return encoded[:bcrypt.truncate_size]


def get_password_hash(password: str) -> str:
    return pwd_context.hash(bcrypt_input(password))


def verify_password(plain_password: str, hashed_password: str) -> bool:
    try:
        parsed = bcrypt.from_string(hashed_password)
    except (ValueError, TypeError):
        return False
    return parsed.checksum is not None and pwd_context.verify(bcrypt_input(plain_password), hashed_password)


def create_access_token(*, data: dict, expires_delta: timedelta = None):
    to_encode = data.copy()
    if expires_delta:
        expire = datetime.utcnow() + expires_delta
    else:
        expire = datetime.utcnow() + timedelta(minutes=43200000)
    to_encode.update({"exp": expire})
    encoded_jwt = jwt.encode(to_encode, SECRET_KEY, algorithm=ALGORITHM)
    return encoded_jwt

def verify_access_token(token : str):
    decoded_data = jwt.decode(jwt=token,
                              key='secret',
                              algorithms=["HS256"])
    print(decoded_data)
    return decoded_data
