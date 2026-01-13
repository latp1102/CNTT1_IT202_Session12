CREATE DATABASE IF NOT EXISTS social_network_pro
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE social_network_pro;

SET FOREIGN_KEY_CHECKS = 0;

-- Tạo bảng
CREATE TABLE users (
  user_id INT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(50) UNIQUE NOT NULL,
  password VARCHAR(100) NOT NULL,
  email VARCHAR(100) UNIQUE NOT NULL,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE posts (
  post_id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  content TEXT NOT NULL,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT posts_fk_users FOREIGN KEY (user_id) REFERENCES users(user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE comments (
  comment_id INT AUTO_INCREMENT PRIMARY KEY,
  post_id INT NOT NULL,
  user_id INT NOT NULL,
  content TEXT NOT NULL,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT comments_fk_posts FOREIGN KEY (post_id) REFERENCES posts(post_id) ON DELETE CASCADE,
  CONSTRAINT comments_fk_users FOREIGN KEY (user_id) REFERENCES users(user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE likes (
  post_id INT NOT NULL,
  user_id INT NOT NULL,
  PRIMARY KEY (post_id, user_id),
  CONSTRAINT likes_fk_posts FOREIGN KEY (post_id) REFERENCES posts(post_id) ON DELETE CASCADE,
  CONSTRAINT likes_fk_users FOREIGN KEY (user_id) REFERENCES users(user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE friends (
  user_id INT NOT NULL,
  friend_id INT NOT NULL,
  status varchar(20) CHECK (status IN ('pending','accepted')) default 'pending',
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (user_id, friend_id),
  CONSTRAINT friends_fk_user1 FOREIGN KEY (user_id) REFERENCES users(user_id),
  CONSTRAINT friends_fk_user2 FOREIGN KEY (friend_id) REFERENCES users(user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

insert into users (username, password, email) values
('an',   '123', 'an@gmail.com'),
('binh', '123', 'binh@gmail.com'),
('chi',  '123', 'chi@gmail.com'),
('duy',  '123', 'duy@gmail.com'),
('ha',   '123', 'ha@gmail.com'),
('hieu', '123', 'hieu@gmail.com'),
('hoa',  '123', 'hoa@gmail.com'),
('khanh','123', 'khanh@gmail.com'),
('lam',  '123', 'lam@gmail.com'),
('linh', '123', 'linh@gmail.com');

insert into posts (user_id, content) values
(1, 'chào mọi người, hôm nay mình học mysql'),
(2, 'ai có tài liệu sql cơ bản không?'),
(3, 'join nhiều bảng hơi rối nhưng rất hay'),
(1, 'mình đang làm mini mạng xã hội'),
(4, 'foreign key giúp dữ liệu sạch hơn'),
(5, 'group by + having đúng là đau não'),
(6, 'tối ưu query nhớ dùng explain'),
(7, 'index nhiều quá cũng không tốt'),
(8, 'ai đang học database giống mình không?'),
(9, 'cuối tuần luyện sql tiếp thôi');

insert into comments (post_id, user_id, content) values
(1, 2, 'chúc bạn học tốt nhé'),
(1, 3, 'mysql khá dễ cho người mới'),
(2, 1, 'mình có vài link để lát gửi'),
(3, 4, 'join quen rồi sẽ thấy rất sướng'),
(3, 5, 'quan trọng là hiểu quan hệ'),
(4, 6, 'project kiểu này rất hay'),
(5, 1, 'fk giúp tránh dữ liệu mồ côi'),
(6, 2, 'having dùng đúng lúc rất mạnh'),
(7, 3, 'explain giúp debug query cực tốt'),
(8, 4, 'index sai còn chậm hơn không có');

insert into likes (post_id, user_id) values
(1, 2),
(1, 3),
(1, 4),
(2, 1),
(2, 3),
(3, 1),
(3, 2),
(4, 5),
(5, 6),
(5, 7),
(6, 1),
(6, 2),
(7, 3),
(8, 4),
(9, 5);

-- bài1
insert into users(username, password, email)
value('annguyen', '123456', 'an@gmail.com');
select * from users;
-- bài 2
create view vw_public_users as
select user_id, username, created_at
from users;
select * from vw_public_users;
select user_id, username, created_at from users;
-- bài 3
create index idx_users_username on users(username);
select * from users
where username = 'annguyen';
-- bài 4
delimiter //
create procedure sp_create_post(
	in p_user_id int,
    in p_content text
)
begin
if exists(select 1 from users where user_id = p_user_id) then
    insert into posts(user_id, content)
    values(p_user_id, p_content);
else
	signal sqlstate '45000'
    set message_text = 'user không tồn tại';
end if;
end //
delimiter ;
call sp_create_post(1, 'xin chào social network');
-- bài 5
create view vw_recent_posts as
select p.post_id, u.username, p.content, p.created_at
from posts p join users u on p.user_id = u.user_id
where p.created_at >= now() - interval 7 day;
select * from vw_recent_posts
order by created_at desc;
-- bài 6
create index idx_posts_user on posts(user_id);
create index idx_posts_user_created on posts(user_id, created_at);
select * from posts
where user_id = 1
order by created_at desc;
-- bài 7
delimiter //
create procedure sp_count_posts(
	in p_user_id int,
    out p_total int
)
begin
	select count(*)
    into p_total
    from posts
    where user_id = p_user_id;
end //
delimiter ;
call sp_count_posts(1, @total);
select @total as total_posts;
-- bài 8   
drop view if exists vw_active_users;
create view vw_active_users as
select u.user_id, u.username
from users u
where exists(
	select 1 from posts p
    where p.user_id = u.user_id
)
with check option;
insert into vw_active_users(user_id, username)
values (100, 'test');
-- bài 9
delimiter //
create procedure sp_add_friend(
	in p_user_id int,
    in p_friend_id int
)
begin
if p_user_id = p_friend_id then
	signal sqlstate '45000'
    set message_text = 'Không cho kết bạn với chính mình';
else
	insert into friends(user_id, friend_id, status)
    values(p_user_id, p_friend_id, 'pending');
end if;
end //
delimiter ;
-- bài 10
delimiter //
create procedure sp_suggest_friends(
	in p_user_id int,
    inout p_limit int
)
begin
declare counter int default 0;
while counter < p_limit do
	select u.user_id, u.username
    from users u
    where u.user_id != p_user_id
    limit counter, 1;
    set counter = counter + 1;
end while;
end //
delimiter ;
-- bài 11
create index idx_likes_post on likes(post_id);
create view vw_top_posts as
select p.post_id, p.content, count(l.user_id) as total_likes
from posts p
left join likes l on p.post_id = l.post_id
group by p.post_id
order by total_likes desc
limit 5;
-- bài 12
delimiter $$
create procedure sp_add_comment(
    in p_user_id int,
    in p_post_id int,
    in p_content text
)
begin
    if not exists (select 1 from users where user_id = p_user_id) then
        signal sqlstate '45000'
        set message_text = 'user không tồn tại';
    elseif not exists (select 1 from posts where post_id = p_post_id) then
        signal sqlstate '45000'
        set message_text = 'post not không tồn tại';
    else
        insert into comments(user_id, post_id, content)
        values (p_user_id, p_post_id, p_content);
    end if;
end$$
delimiter ;
create view vw_post_comments as
select c.content, u.username, c.created_at
from comments c
join users u on c.user_id = u.user_id;
-- bài 13
delimiter $$
create procedure sp_like_post(
    in p_user_id int,
    in p_post_id int
)
begin
if exists (select 1 from likes
	where user_id = p_user_id and post_id = p_post_id) then
	signal sqlstate '45000'
	set message_text = 'User đã thích post';
else
	insert into likes(user_id, post_id)
	values (p_user_id, p_post_id);
end if;
end$$
delimiter ;
create view vw_post_likes as
select post_id, count(*) as total_likes
from likes
group by post_id;
-- bài 14
delimiter $$

create procedure sp_search_social(
    in p_option int,
    in p_keyword varchar(100)
)
begin
    if p_option = 1 then
        select * from users
        where username like concat('%', p_keyword, '%');
    elseif p_option = 2 then
        select * from posts
        where content like concat('%', p_keyword, '%');
    else
        signal sqlstate '45000'
        set message_text = 'invalid option';
    end if;
end$$
delimiter ;
call sp_search_social(1, 'an');
call sp_search_social(2, 'database');

