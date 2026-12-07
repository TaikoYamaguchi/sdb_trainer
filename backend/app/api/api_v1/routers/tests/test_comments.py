from datetime import datetime

from app.db.models import Comment


def test_per_history_comments_group_replies_and_exclude_other_histories(client, test_db):
    rows = [(1, 10, 0), (2, 10, 0), (3, 10, 2), (4, 10, 1), (5, 10, 1), (6, 11, 0)]
    created = datetime(2026, 1, 2, 12)
    for cid, history, parent in rows:
        test_db.add(Comment(id=cid, history_id=history, reply_id=parent, writer_email="fixture@example.invalid",
                            writer_nickname="writer", content=f"comment-{cid}", password="", likes=[], dislikes=[],
                            comment_created_at=created, comment_modified_at=created))
    test_db.commit()

    for history, expected in [(10, [1, 4, 5, 2, 3]), (11, [6]), (12, [])]:
        response = client.get(f"/api/comments/{history}")
        assert response.status_code == 200
        assert [(row["id"], row["history_id"], row["content"]) for row in response.json()] == [
            (cid, history, f"comment-{cid}") for cid in expected
        ]
