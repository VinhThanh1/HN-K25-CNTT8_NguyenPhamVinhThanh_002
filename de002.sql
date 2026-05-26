create database de002;
use de002;
drop database de002;
create table customers (
	customer_id varchar(10) primary key,
    full_name varchar(50) not null,
    phone_number varchar(15) not null unique,
    email varchar(100) not null unique,
    join_date date default (current_date())
);

create table insurance_packages (
	package_id varchar(10) primary key,
    package_name varchar(50) not null unique,
    max_limit decimal(12,2) check (max_limit > 0),
    base_premium decimal(12,2) check (base_premium > 0)
);

create table policies (
	policy_id varchar(10) primary key,
    customer_id varchar(10),
    package_id varchar(19),
    start_date date not null,
    end_date date not null,
    p_status enum('Active', 'Expired','Cancelled') default 'Active',
    
    foreign key (customer_id) references customers(customer_id),
    foreign key (package_id) references insurance_packages(package_id),
    check (end_date > start_date)
);

create table claims (
	claim_id varchar(10) primary key,
    policy_id varchar(10),
    claim_date date default (current_date()),
    claim_amount decimal(12,2) check (claim_amount > 0),
    c_status enum('Pending','Approved','Rejected') default 'Pending',
    
    foreign key (policy_id) references policies(policy_id)
);

create table claim_processing_log (
	log_id int primary key auto_increment,
    claim_id varchar(10),
    action_detail varchar(255),
    recorded_at datetime default current_timestamp,
    processor varchar(50) not null,
    
    foreign key (claim_id) references claims(claim_id)
);

insert into customers(customer_id,full_name,phone_number,email,join_date)
values 	('C001','Nguyen Hoang Long','0901112223','long,nh@gmail.com','2024-01-15'),
		('C002','Tran Thi Kim Anh','0988877766','anh.tk@yahoo.com','2024-03-10'),
        ('C003','Le Hoang Nam','0903334445','nam.lh@outlook.com','2025-05-20'),
        ('C004','Pham Minh Duc','0355556667','duc.pm@gmail.com','2025-08-12'),
        ('C005','Hoang Thu Thao','0779998881','thao.ht@gmail.com','2025-12-20');
        
insert into insurance_packages(package_id,package_name,max_limit,base_premium)
values	('PKG01','Bảo hiểm sức khỏe Gold',500000000,5000000),
		('PKG02','Bảo hiểm ô tô Liberty',1000000000,15000000),
        ('PKG03','Bảo hiểm nhân thọ an bình',2000000000,25000000),
        ('PKG04','Bảo hiểm du lịch quốc tế',100000000,1000000),
        ('PKG05','Bảo hiểm tai nạn 24/7',200000000,2500000);
        
insert into policies(policy_id,customer_id,package_id,start_date,end_date,p_status)
values	('POL101','C001','PKG01','2024-01-15','2025-01-15','Expired'),
		('POL102','C002','PKG02','2024-03-10','2027-03-10','Active'),
        ('POL103','C003','PKG03','2024-05-20','2035-05-20','Active'),
        ('POL104','C004','PKG04','2025-08-12','2025-09-12','Expired'),
        ('POL105','C005','PKG01','2026-01-01','2027-01-01','Active');
        
insert into claims(claim_id,policy_id,claim_date,claim_amount,c_status)
values	('CLM901','POL102','2024-06-15',12000000,'Approved'),
		('CLM902','POL103','2025-10-20',50000000,'Pending'),
        ('CLM903','POL101','2024-11-05',5500000,'Approved'),
        ('CLM904','POL105','2026-01-15',2000000,'Rejected'),
        ('CLM905','POL102','2025-02-10',120000000,'Approved'),
        ('CLM906','POL105','2026-06-01',600000000,'Pending');
        
insert into claim_processing_log(claim_id,action_detail,recorded_at,processor)
values	('CLM901','Đã nhận hồ sơ hiện trường','2024-06-15 9:00:00','Admin_01'),
		('CLM901','Chấp nhận bồi thường xe tai nạn','2024-06-20 14:30:00','Admin_01'),
        ('CLM902','Đang thẩm định hồ sơ bệnh án','2025-10-21 10:00:00','Admin_02'),
        ('CLM903','Payment processed to customer','2024-11-05 10:00:00','SYSTEM'),
        ('CLM904','Từ chối do lỗi cố ý của khách hàng','2026-01-16 16:00:00','Admin_03'),
        ('CLM905','Đã thanh toán qua chuyển khoản','2025-02-15 8:30:00','Accountant_01');
        

-- Câu 2
update insurance_packages
set base_premium = base_premium * 0.15
where max_limit > 500000000;

-- Câu 3
delete from claim_processing_log c 
where recorded_at < '2025-06-07';

-- III
-- Câu 1
select p.policy_id, p.customer_id, p.end_date
from policies p 
where p_status = 'ACTIVE' and (end_date >= '2027-01-01' and end_date <='2027-12-31');

-- Câu 2
select c.full_name, c.email
from customers c
where full_name like '%Hoang%' and join_date > '2025-01-01';

-- Câu 3
select *
from claims
order by claim_amount desc
limit 3 offset 1;

-- IV
-- Câu 1
select c.full_name, p.package_name, po.start_date, clm.claim_amount
from policies po join customers c on po.customer_id = c.customer_id
					join insurance_packages p on po.package_id = p.package_id
					left join claims clm on po.policy_id = clm.policy_id;
                    
-- Câu 2
select c.customer_id, c.full_name, sum(clm.claim_amount) as total_amount
from policies po join customers c on po.customer_id = c.customer_id
					join claims clm on po.policy_id = clm.policy_id
where clm.c_status = 'Approved'
group by c.customer_id
having sum(clm.claim_amount) > 50000000;
                    
-- V
-- Câu 1
create index idx_policy_status_date on policies (p_status, start_date);

-- Câu 2
create view vw_customer_summary as
select c.full_name, count(po.p_status), sum(p.base_premium)
from policies po join customers c on po.customer_id = c.customer_id
					join insurance_packages p on po.package_id = p.package_id
where po.p_status = 'Active';
                    
