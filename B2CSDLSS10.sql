create database ss10b2;
use ss10b2;

-- tạo bảng patients (chưa có index để test hiệu năng ban đầu)
create table patients (
    patient_id int auto_increment primary key,
    full_name varchar(100),
    phone varchar(20),
    age int,
    address varchar(255)
);

-- tạo procedure chèn 500k dữ liệu giả lập
delimiter //
create procedure seedpatients()
begin
    declare i int default 1;
    while i <= 500000 do
        insert into patients (full_name, phone, age, address)
        values (concat('patient ', i), concat('090', i), floor(rand()*100), 'ho chi minh city');
        set i = i + 1;
    end while;
end //
delimiter ;

-- gọi procedure để nạp dữ liệu lớn
call seedpatients();

-- đo tốc độ đọc (chưa có index)
-- explain phân tích cách db scan dữ liệu (thường full table scan → chậm)
explain select * from patients where phone = '0901000';

-- query thực tế (có thể mất ~3s do 500k dòng)
select * from patients where phone = '0901000';

-- tạo index
-- index giúp tăng tốc tìm kiếm theo phone (trade-off insert/update sẽ chậm hơn)
create index idx_phone on patients(phone);

-- đo lại tốc độ đọc (sau khi có index)
-- explain lúc này dùng index → tìm nhanh hơn nhiều
explain select * from patients where phone = '0901000';

select * from patients where phone = '0901000';

-- đo tốc độ ghi
-- insert 1000 dòng (khi đã có index → chậm hơn do phải cập nhật index)
delimiter //
create procedure insert_test()
begin
    declare i int default 1;
    while i <= 1000 do
        insert into patients (full_name, phone, age, address)
        values (concat('new patient ', i), concat('091', i), 30, 'hn');
        set i = i + 1;
    end while;
end //
delimiter ;

call insert_test();

-- kết luận
-- index tăng tốc độ đọc select rất nhiều
-- đổi lại giảm tốc độ ghi insert update vì phải cập nhật chỉ mục
-- phù hợp hệ thống đọc nhiều hơn ghiB2CSDLSS