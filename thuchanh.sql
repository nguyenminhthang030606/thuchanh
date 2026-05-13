-- drop database de012;
create database de012;
use de012;

create table Customers(
	customer_id varchar(5) primary key not null,
    full_name varchar(50) not null,
    phone varchar(10) not null unique,
    email varchar(50) not null unique,
    registration_date timestamp default current_timestamp
);

create table Internet_Packages(
	Package_ID varchar(5) primary key not null,
    Package_Name varchar(50) not null,
    Max_Speed int not null check(Max_Speed > 0),
    Monthly_Fee decimal(10,2) not null
);

create table Subscriptions(
	Subscription_ID varchar(10) primary key not null,
    Customer_ID varchar(10) not null,
    Package_ID varchar(10) not null,
    Start_Date date not null,
    End_Date date ,
    status varchar(50) not null check(status in ('Active', 'Expired', 'Cancelled')),
    foreign key (Customer_ID) references Customers(Customer_ID),
    foreign key (Package_ID) references Internet_Packages(Package_ID)
);

create table Support_Tickets(
	Ticket_ID varchar(10) primary key not null,
    Subscription_ID varchar(10) not null,
    Created_Date date not null,
    Issue_Content varchar(55),
    Status varchar(55) not null check(Status in ('Pending', 'Resolved', 'Rejected'))
);

create table Ticket_Processing_Log(
	Log_ID varchar (10) primary key not null,
    Ticket_ID varchar(10) not null,
    Subscription_ID varchar(10) not null,
    Action_Detail varchar(55) not null,
    Recorded_At timestamp not null,
    Processor varchar(100) not null,
    foreign key(Ticket_ID) references Support_Tickets(Ticket_ID),
    foreign key(Subscription_ID) references Subscriptions(Subscription_ID)
);

insert into Customers(Customer_ID,Full_Name,Phone,Email,registration_date)values
('C001', 'Nguyen Minh Quan', '0901112233', 'quan.nm@gmail.com', '2024-01-10'),
('C002', 'Tran Bao Chau', '0988777666', 'chau.tb@yahoo.com', '2024-04-15'),
('C003', 'Le Hoang Kiet', '0903334455', 'kiet.lh@gmail.com', '2025-03-20'),
('C004', 'Pham Gia Bao', '0355556677', 'bao.pg@outlook.com', '2025-09-01'),
('C005', 'Hoang Minh Thu', '0779998811', 'thu.hm@gmail.com', '2026-02-01');

insert into Internet_Packages(Package_ID,Package_Name,Max_Speed,Monthly_Fee) values
('PKG01', 'Fiber Basic', 100, 250000),
('PKG02', 'Fiber Premium', 300, 500000),
('PKG03', 'Fiber Business', 500, 1200000),
('PKG04', 'Gaming Ultra', 1000, 2000000),
('PKG05', 'Home Economy', 50, 180000);

insert into Subscriptions(Subscription_ID,Customer_ID,Package_ID,Start_Date,End_Date,status) values
('SUB101', 'C001', 'PKG01', '2024-01-10', '2025-01-10', 'Expired'),
('SUB102', 'C002', 'PKG02', '2024-04-15', '2026-04-15', 'Active'),
('SUB103', 'C003', 'PKG03', '2025-03-20', '2027-03-20', 'Active'),
('SUB104', 'C004', 'PKG05', '2025-09-01', '2026-09-01', 'Active'),
('SUB105', 'C005', 'PKG04', '2026-02-01', '2027-02-01', 'Active');

insert into Support_Tickets(Ticket_ID,Subscription_ID,Created_Date,Issue_Content,Status) values
('TIC901', 'SUB102', '2024-06-01', 'Mất kết nối internet', 'Resolved'),
('TIC902', 'SUB103', '2025-05-10', 'Mạng chậm vào buổi tối', 'Pending'),
('TIC903', 'SUB101', '2024-11-15', 'Lỗi modem wifi', 'Resolved'),
('TIC904', 'SUB104', '2025-12-20', 'Không vào được mạng', 'Rejected'),
('TIC905', 'SUB105', '2026-03-05', 'Yêu cầu nâng cấp modem', 'Pending');
DELETE FROM Ticket_Processing_Log WHERE Log_ID IN ('L001','L002','L003','L004','L005');

insert into Ticket_Processing_Log(Log_ID,Ticket_ID,Subscription_ID,Action_Detail,Recorded_At,Processor)values
('L001', 'TIC901', 'SUB102', 'da kiem tra duong chuyen', '2024-06-01 09:00:00', 'Staff_01'),
('L002', 'TIC901', 'SUB102', 'Hoan tat sua loi internet', '2024-06-01 14:00:00', 'Staff_01'),
('L003', 'TIC902', 'SUB103', 'dang xu ly toc đo mang', '2025-05-11 10:30:00', 'Staff_02'),
('L004', 'TIC904', 'SUB104', 'Tu choi ho tro do loi khach hang', '2025-12-21 15:00:00', 'Staff_03'),
('L005', 'TIC905', 'SUB105', 'da tiep nhan yeu cau nang cap', '2026-03-05 16:30:00', 'Staff_04');

select * from Customers;
select * from Internet_Packages;
select* from Subscriptions;
select * from Support_Tickets;
select * from Ticket_Processing_Log;

SET SQL_SAFE_UPDATES = 0;

update Internet_Packages
set Monthly_Fee = Monthly_Fee * 1.10
where Max_Speed  > 300 and Package_ID is not null;

delete from Ticket_Processing_Log
where Recorded_At <  '2025-01-01';

select*
from Subscriptions
where status = 'Active'
and year(End_date) = 2027;

select c.Full_Name,c.email
from Customers as c 
join Subscriptions as S on C.Customer_ID = S.Customer_ID
where full_name like '%Hoang%'
and year(S.Start_Date) = 2025;

select * from Internet_Packages
order by Monthly_Fee  desc 
limit 3;

select c.Full_Name as Ten_khach_hang,
       p.Package_Name as Ten_goi_cuoc,
       s.Start_Date as Ngay_dang_ky,
       r.Issue_Content as noi_dung_yeu_cau_ho_tro
from Customers as c
join Subscriptions as s 
    on c.Customer_ID = s.Customer_ID
join Internet_Packages as p 
    on s.Package_ID = p.Package_ID
left join Support_Tickets as r 
    on s.Subscription_ID = r.Subscription_ID;

select c.Full_Name as Ten_khach_hang,
       count(r.Ticket_ID) as So_yeu_cau_da_xu_ly
from Customers as c
join Subscriptions as s
    on c.Customer_ID = s.Customer_ID
join Support_Tickets as r
    on s.Subscription_ID = r.Subscription_ID
where r.Status = 'Resolved'
group by c.Customer_ID, c.Full_Name
having count(r.Ticket_ID) >= 1;

select p.Package_Name as Ten_goi_cuoc,
       count(s.Customer_ID) as So_luong_khach_hang
from Internet_Packages as p
join Subscriptions as s
    on p.Package_ID = s.Package_ID
group by p.Package_ID, p.Package_Name
order by So_luong_khach_hang desc
limit 1;