drop database if exists studentmanagement;
create database studentmanagement;
use studentmanagement;

-- =============================================
-- 1. table structure
-- =============================================

-- table: students
create table students (
    studentid char(5) primary key,
    fullname varchar(50) not null,
    totaldebt decimal(10,2) default 0
);

-- table: subjects
create table subjects (
    subjectid char(5) primary key,
    subjectname varchar(50) not null,
    credits int check (credits > 0)
);

-- table: grades
create table grades (
    studentid char(5),
    subjectid char(5),
    score decimal(4,2) check (score between 0 and 10),
    primary key (studentid, subjectid),
    constraint fk_grades_students foreign key (studentid) references students(studentid),
    constraint fk_grades_subjects foreign key (subjectid) references subjects(subjectid)
);

-- table: gradelog
create table gradelog (
    logid int primary key auto_increment,
    studentid char(5),
    oldscore decimal(4,2),
    newscore decimal(4,2),
    changedate datetime default current_timestamp
);

-- =============================================
-- 2. seed data
-- =============================================

-- insert students
insert into students (studentid, fullname, totaldebt) values 
('sv01', 'ho khanh linh', 5000000),
('sv03', 'tran thi khanh huyen', 0);

-- insert subjects
insert into subjects (subjectid, subjectname, credits) values 
('sb01', 'co so du lieu', 3),
('sb02', 'lap trinh java', 4),
('sb03', 'lap trinh c', 3);

-- insert grades
insert into grades (studentid, subjectid, score) values 
('sv01', 'sb01', 8.5), -- passed
('sv03', 'sb02', 3.0); -- failed

-- end of file

/*
câu 1 (trigger - 2đ): nhà trường yêu cầu điểm số (score) nhập vào hệ thống phải luôn hợp lệ (từ 0 đến 10). hãy viết một trigger có tên tg_checkscore chạy trước khi thêm (before insert) dữ liệu vào bảng grades.
nếu người dùng nhập score < 0 thì tự động gán về 0.
nếu người dùng nhập score > 10 thì tự động gán về 10.
*/

delimiter //

create trigger tg_checkscore 
before insert on grades
for each row
begin
    if new.score<0 then
        set new.score=0;
    elseif new.score>10 then
        set new.score=10;
    end if;
end //

delimiter ;

/*
câu 2 (transaction - 2đ): viết một đoạn script sử dụng transaction để thêm một sinh viên mới. yêu cầu đảm bảo tính trọn vẹn "all or nothing" của dữ liệu:
bắt đầu transaction.
thêm sinh viên mới vào bảng students: studentid = 'sv02', fullname = 'ha bich ngoc'.
cập nhật nợ học phí (totaldebt) cho sinh viên này là 5,000,000.
xác nhận (commit) transaction.
*/

delimiter //

create procedure add_student (in p_studentid char(5), in p_fullname varchar(50))
begin
   declare exit handler for sqlexception
    begin
        rollback;
        signal sqlstate '45000'
        set message_text = 'them hoc sinh that bai';
    end;

    start transaction;

    insert into students (studentid, fullname, totaldebt)
    values (p_studentid, p_fullname, 5000000);

    commit;
end //

delimiter ;
