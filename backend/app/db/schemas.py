from datetime import datetime
from pydantic import (
    BaseModel,
    BeforeValidator,
    ConfigDict,
    PlainSerializer,
    model_validator,
)
from pydantic.json_schema import SkipJsonSchema
from pydantic_core import PydanticCustomError
import typing as t
import math


def legacy_integer(value):
    if isinstance(value, float) and math.isfinite(value):
        return int(value)
    if isinstance(value, str):
        try:
            return int(value)
        except ValueError:
            raise ValueError("value is not a valid integer")
    return value


def legacy_string(value):
    if isinstance(value, (bool, int, float)):
        return str(value)
    return value


Integer = t.Annotated[int, BeforeValidator(legacy_integer)]
String = t.Annotated[str, BeforeValidator(legacy_string)]
WireDatetime = t.Annotated[
    datetime,
    PlainSerializer(datetime.isoformat, return_type=str, when_used="json"),
]


class ApiModel(BaseModel):
    @model_validator(mode="before")
    @classmethod
    def legacy_object_input(cls, value):
        if isinstance(value, (str, list, int, float, bool)):
            if cls.model_config.get("from_attributes"):
                # V1 ORM models read individual attributes on a non-object body.
                return {}
            try:
                return dict(value)
            except (ValueError, TypeError):
                raise PydanticCustomError(
                    "dict_type", "value is not a valid dict"
                )
        return value


class UserCore(ApiModel):
    username: String
    nickname: String
    image: String = ""
    height: float
    weight: float
    height_unit: String
    weight_unit: String
    selfIntroduce: t.Union[String, SkipJsonSchema[None]] = None
    favor_exercise: t.List[String] = []


class UserBase(UserCore):
    isMan: bool
    body_stats: t.Any = None


class UserOut(UserBase):
    selfIntroduce: String
    history_cnt: Integer
    comment_cnt: Integer
    like: t.List[String] = []
    dislike: t.List[String] = []
    liked: t.List[String] = []
    disliked: t.List[String] = []
    pass


class UserCreate(UserBase):
    model_config = ConfigDict(from_attributes=True)
    password: String
    phone_number: String
    email: String


class UserEdit(UserBase):
    model_config = ConfigDict(from_attributes=True)
    password: t.Union[String, SkipJsonSchema[None]] = None


class User(UserBase):
    model_config = ConfigDict(from_attributes=True)
    id: Integer
    email: String
    is_active: bool = True
    is_superuser: bool = False
    level: Integer = 1
    point: Integer = 0
    created_at: WireDatetime
    like: list
    dislike: list
    liked: list
    disliked: list
    selfIntroduce: String
    history_cnt: Integer
    comment_cnt: Integer


class HistoryBase(ApiModel):
    model_config = ConfigDict(from_attributes=True)
    user_email: String
    exercises: t.Any = None
    new_record: Integer
    workout_time: Integer
    like: list
    dislike: list
    image: list
    comment: String
    nickname: String


class HistoryDelete(ApiModel):
    model_config = ConfigDict(from_attributes=True)
    user_email: String
    exercises: t.Any = None
    new_record: Integer
    workout_time: Integer
    like: list
    dislike: list
    image: list
    comment: String
    nickname: String


class ExercisesBase(ApiModel):
    model_config = ConfigDict(from_attributes=True)
    user_email: String
    exercises: t.Any = None
    modified_number: Integer


class WorkoutBase(ApiModel):
    model_config = ConfigDict(from_attributes=True)
    user_email: String
    id: Integer
    routinedatas: t.Any = None


class WorkoutCreate(WorkoutBase):
    pass


class HistoryCreate(HistoryBase):
    pass


class ExercisesCreate(ExercisesBase):
    pass


class WorkoutOut(WorkoutBase):
    id: Integer
    date: WireDatetime


class HistoryOut(HistoryBase):
    id: Integer
    date: WireDatetime
    comment_length: Integer
    isVisible: bool = True


class ExercisesOut(ExercisesBase):
    id: Integer
    date: WireDatetime


class ExercisesAll(ApiModel):
    exercisedatas: String


class HistoryAll(ApiModel):
    sdbdatas: String


class ManageVisibleHistory(ApiModel):
    history_id: Integer
    status: String


class ManageLikeHistory(ApiModel):
    history_id: Integer
    email: String
    status: String
    disorlike: String


class ManageLikeUser(ApiModel):
    liked_email: String
    email: String
    status: String
    disorlike: String


class ManageUserFavor(ApiModel):
    liked_email: String
    email: String
    status: String
    disorlike: String


class HistoryCommentEdit(ApiModel):
    id: Integer
    email: String
    comment: String


class HistoryExercisesEdit(ApiModel):
    id: Integer
    email: String
    exercises: t.Any = None


class CommentBase(ApiModel):
    model_config = ConfigDict(from_attributes=True)
    history_id: Integer
    reply_id: Integer
    writer_email: String
    writer_nickname: String
    content: String


class CommentCreate(CommentBase):
    pass


class CommentOut(CommentBase):
    id: Integer
    likes: list
    dislikes: list
    comment_created_at: WireDatetime
    comment_modified_at: WireDatetime


class CommentDelete(ApiModel):
    id: Integer


class ManageLikeComment(ApiModel):
    comment_id: Integer
    email: String
    status: String
    disorlike: String


class TemporaryImageCreate(ApiModel):
    model_config = ConfigDict(from_attributes=True)
    image: String = ""
    views: Integer = 0


class TemporaryImage(TemporaryImageCreate):
    id: Integer


class TemporaryVideoCreate(ApiModel):
    model_config = ConfigDict(from_attributes=True)
    video: String = ""
    views: Integer = 0


class TemporaryVideo(TemporaryVideoCreate):
    id: Integer


class Token(ApiModel):
    access_token: String
    token_type: String


class TokenData(ApiModel):
    email: t.Union[String, SkipJsonSchema[None]] = None
    permissions: String = "user"


class FindUser(ApiModel):
    phone_number: String


class FindUserCode(FindUser):
    verifyCode: String


class VersionOut(ApiModel):
    version_num: String


class FamousBase(ApiModel):
    model_config = ConfigDict(from_attributes=True)
    id: Integer
    type: Integer
    user_email: String
    image: String = ""
    routinedata: t.Any = None
    like: list
    dislike: list
    level: Integer
    subscribe: Integer = 0
    category: list


class FamousCreate(FamousBase):
    pass


class FamousOut(FamousBase):
    id: Integer
    type: Integer
    subscribe: Integer
    category: list


class ManageLikeFamous(ApiModel):
    famous_id: Integer
    email: String
    status: String
    disorlike: String


class UserFCMTokenIn(ApiModel):
    fcm_token: String


class UserBodyStatIn(ApiModel):
    body_stats: t.Any = None


class InterviewBase(ApiModel):
    model_config = ConfigDict(from_attributes=True)
    user_email: String
    user_nickname: String
    title: String
    content: String
    tags: list


class InterviewCreate(InterviewBase):
    pass


class InterviewOut(InterviewBase):
    id: Integer
    reply_id: t.Union[Integer, SkipJsonSchema[None]] = None
    progress: String
    like: list
    date: WireDatetime


class ManageLikeInterview(ApiModel):
    interview_id: Integer
    email: String
    status: String
    disorlike: String


class ManageStatusInterview(ApiModel):
    interview_id: Integer
    email: String
    status: String


class HistoryImage(ApiModel):
    model_config = ConfigDict(from_attributes=True)
    image: list


class NotificationBase(ApiModel):
    model_config = ConfigDict(from_attributes=True)
    title: String
    content: t.Any = None
    images: list
    ispopup: bool


class NotificationCreate(NotificationBase):
    pass


class NotificationOut(NotificationBase):
    id: Integer
    title: String
    ispopup: bool
    date: WireDatetime


class NotificationIn(ApiModel):
    notification: String
