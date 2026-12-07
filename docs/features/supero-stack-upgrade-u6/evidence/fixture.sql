CREATE ROLE u6_readers NOLOGIN;
CREATE ROLE u6_reader LOGIN PASSWORD 'synthetic_only';
GRANT u6_readers TO u6_reader;
GRANT CONNECT ON DATABASE :"db" TO u6_readers WITH GRANT OPTION;
REVOKE TEMPORARY ON DATABASE :"db" FROM PUBLIC, supero_test;
ALTER ROLE u6_reader IN DATABASE :"db" SET statement_timeout TO '7s';
CREATE EXTENSION "uuid-ossp";
GRANT USAGE ON SCHEMA public TO u6_readers;
INSERT INTO "user" (email,hashed_password,username,nickname,height,weight,height_unit,weight_unit,created_at,level,point,"isMan",is_active,is_superuser,history_cnt,comment_cnt,body_stats, "like",dislike)
SELECT n||'@example.invalid','synthetic',n,n,175,70,'cm','kg','2026-01-01',1,0,true,true,false,1,0,'{"한글": [1, null]}','{}','{}'
FROM unnest(ARRAY['first','second']) n;
INSERT INTO workout (user_email,routinedatas,date) VALUES ('first@example.invalid','[{"sets":[3, 2],"운동":"수영"}]','2026-01-02');
INSERT INTO history (user_email,exercises,date,new_record,workout_time,nickname,comment_length,"isVisible", "like",dislike,image,comment)
VALUES ('first@example.invalid','[{"sets":[3,2]}]','2026-01-02',1,42,'first',1,true,'{}','{}','{}','운동');
INSERT INTO exercises (user_email,exercises,date,modified_number) VALUES ('first@example.invalid','[]','2026-01-02',3);
INSERT INTO comment (history_id,reply_id,writer_email,writer_nickname,content,comment_created_at,comment_modified_at)
VALUES (1,0,'second@example.invalid','second','좋아요','2026-01-03','2026-01-03');
INSERT INTO "temporaryImage" (image,views) VALUES ('synthetic.png',2);
INSERT INTO "temporaryVideo" (video,views) VALUES ('synthetic.mp4',1);
INSERT INTO version (version_num) VALUES ('u6-synthetic');
INSERT INTO famous (type,user_email,routinedata,date) VALUES (1,'first@example.invalid','{"복구":true}','2026-01-02');
INSERT INTO interview (user_email,user_nickname,progress,content,date,modified_number) VALUES ('second@example.invalid','second','done','합성','2026-01-02',1);
INSERT INTO notification (title,content,ispopup,date) VALUES ('synthetic','{"type":"comment"}',false,'2026-01-03');
INSERT INTO push_intent (kind,source_id,recipient_id,author_id,title,body,state,eligible_at,publish_after,published_at,expires_at)
VALUES ('comment',1,1,2,'test','synthetic','pending','2026-01-03T12:00+09','2026-01-03T12:00+09','2026-01-03T12:00+09','2026-01-04T12:00+09');
INSERT INTO push_attempt (intent_id,slot,outcome,reserved_at) VALUES (1,1,'reserved','2026-01-03T12:00+09'),(1,2,'reserved','2026-01-03T12:01+09');
ALTER TABLE "temporaryVideo" OWNER TO u6_readers;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO u6_readers;
GRANT USAGE ON ALL SEQUENCES IN SCHEMA public TO u6_readers;
REVOKE INSERT ON "temporaryVideo" FROM u6_readers;
SELECT setval('push_intent_id_seq',41,true),setval('workout_id_seq',20,false);
