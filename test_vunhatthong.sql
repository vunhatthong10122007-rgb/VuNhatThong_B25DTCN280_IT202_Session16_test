create database carrentalmanagement;
use carrentalmanagement;

create table vehicles (
vehicle_id varchar(10) primary key,
vehicle_name varchar(100),
vehicle_type enum('sedan', 'suv', 'van', 'hatchback'),
daily_rate decimal(15, 2) check (daily_rate > 0),
status enum('available', 'rented', 'maintenance') default 'available'
);

create table clients (
client_id varchar(10) primary key,
full_name varchar(100) not null ,
citizen_id varchar(20) unique not null,
phone_number varchar(15) not null ,
register_date date default (current_date) 
);

create table rentals (
rental_id varchar(10) primary key,
client_id varchar(10) not null ,
vehicle_id varchar(10) not null ,
start_date date not null ,
expected_return_date date not null ,
total_amount decimal(15, 2) check (total_amount >= 0) not null,
status enum('active', 'completed', 'cancelled') default 'active',
foreign key (client_id) references clients(client_id),
foreign key (vehicle_id) references vehicles(vehicle_id)
);

create table payments (
payment_id varchar(10) primary key,
rental_id varchar(10),
payment_date date,
amount decimal(15, 2) check (amount > 0),
method enum('cash', 'card', 'transfer'),
foreign key (rental_id) references rentals(rental_id)
);

create table maintenance_logs (
log_id int auto_increment primary key,
vehicle_id varchar(10),
description text,
maintenance_date date,
cost decimal(15, 2) default 0 check (cost >= 0),
foreign key (vehicle_id) references vehicles(vehicle_id)
);

insert into vehicles values
('v001', 'toyota vios', 'sedan', 700000, 'available'),
('v002', 'hyundai tucson', 'suv', 1200000, 'rented'),
('v003', 'ford transit', 'van', 1800000, 'available'),
('v004', 'mazda cx5', 'suv', 1300000, 'maintenance'),
('v005', 'kia morning', 'hatchback', 500000, 'available');

insert into clients values
('c001', 'nguyen van an', '001199900001', '0901112223', '2024-01-15'),
('c002', 'tran thi bich', '001198800002', '0988877766', '2024-06-20'),
('c003', 'le hoang nam', '001200000003', '0903334445', '2025-03-10'),
('c004', 'nguyen minh duc', '001199500004', '0355556667', '2023-12-05'),
('c005', 'pham thu ha', '001200100005', '0779998881', '2026-01-01');

insert into rentals values
('r001', 'c001', 'v002', '2025-01-10', '2025-01-15', 6000000, 'active'),
('r002', 'c002', 'v001', '2025-02-05', '2025-02-08', 2100000, 'completed'),
('r003', 'c003', 'v003', '2025-03-12', '2025-03-15', 5400000, 'completed'),
('r004', 'c004', 'v005', '2024-12-20', '2024-12-22', 1000000, 'completed'),
('r005', 'c005', 'v004', '2026-01-05', '2026-01-10', 6500000, 'cancelled');

insert into payments values
('p001', 'r002', '2025-02-08', 2100000, 'cash'),
('p002', 'r003', '2025-03-15', 5400000, 'transfer'),
('p003', 'r004', '2024-12-22', 1000000, 'card'),
('p004', 'r001', '2025-01-10', 3000000, 'transfer'),
('p005', 'r005', '2026-01-05', 2000000, 'cash');

insert into maintenance_logs (vehicle_id, description, maintenance_date, cost) values
('v004', 'bao duong dong co', '2025-12-01', 1500000),
('v001', 'thay dau may', '2023-11-15', 300000),
('v003', 'kiem tra phanh', '2024-05-20', 700000),
('v005', 've sinh noi that', '2023-10-10', 200000),
('v002', 'sua dieu hoa', '2025-01-05', 900000);


-- phần 2 : truy vấn cơ bản 
-- câu 1: liệt kê danh sách 
select * from rentals
where start_date between '2025-01-01' and '2025-03-31';

-- câu 2 : lấy thông tin khách hàng 
select full_name, phone_number
from clients
where full_name like 'Nguyen%' and year(register_date) < 2025;

-- câu 3 : 
select * from payments 
order by amount desc
limit 4
offset 2;

-- phần 3 : truy vấn dữ liệu nâng cao 
-- câu 1 : dùng left join 
select vehicle_name, vehicle_type, start_date, total_amount
from rentals r
left join vehicles v
on r.vehicle_id = v.vehicle_id;

-- câu 2 : tổng tiền thanh toán từng khách hàng 
select c.full_name, sum(p.amount) as total_paid
from rentals r
join clients c
on r.client_id = c.client_id
join payments p
on r.rental_id = p.rental_id
group by c.client_id, c.full_name
having sum(p.amount) > 20000000 ;

-- câu 3 : 
select v.vehicle_type, count(r.rental_id) as total_rentals
from rentals r
join vehicles v
on r.vehicle_id = v.vehicle_id
group by v.vehicle_type, v.vehicle_id
order by total_rentals desc
limit 1;

-- phần 4 : 
-- câu 1: tạo index 
create index idx_rental_dates  on rentals(start_date, expected_return_date) ;
