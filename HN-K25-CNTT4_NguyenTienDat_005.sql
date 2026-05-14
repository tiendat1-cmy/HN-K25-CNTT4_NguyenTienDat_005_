create database management;
use  management;

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(255) NOT NULL,
    sku_code VARCHAR(50) NOT NULL UNIQUE,
    category VARCHAR(100) NOT NULL,
    manufacture_date DATE
    
);

CREATE TABLE employees (
    employee_id INT PRIMARY KEY,
    full_name VARCHAR(255) NOT NULL,
    role VARCHAR(100) NOT NULL,
    phone_number VARCHAR(20) NOT NULL UNIQUE,
    performance_score DECIMAL(2,1) DEFAULT 5.0,
    
    CONSTRAINT chk_performance_score
    CHECK (performance_score BETWEEN 0.0 AND 5.0)
);



CREATE TABLE stock_orders (
    order_id INT PRIMARY KEY,
    product_id INT,
    employee_id INT,
    order_time DATETIME NOT NULL,
    quantity INT NOT NULL,
    status VARCHAR(20),
    
    CONSTRAINT fk_stock_product
    FOREIGN KEY (product_id)
    REFERENCES products(product_id),
    
    CONSTRAINT fk_stock_employee
    FOREIGN KEY (employee_id)
    REFERENCES employees(employee_id),
    
    CONSTRAINT chk_quantity
    CHECK (quantity > 0),
    
    CONSTRAINT chk_status
    CHECK (status IN ('Pending', 'Completed', 'Cancelled'))
);

CREATE TABLE order_details (
    detail_id INT PRIMARY KEY,
    order_id INT,
    storage_zone VARCHAR(100) NOT NULL,
    condition_check VARCHAR(255) NOT NULL,
    handling_method TEXT,
    detail_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_detail_order
    FOREIGN KEY (order_id)
    REFERENCES stock_orders(order_id)
);


CREATE TABLE transaction_logs (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    detail_id INT,
    employee_id INT,
    log_time DATETIME NOT NULL,
    note TEXT,
    
    CONSTRAINT fk_log_detail
    FOREIGN KEY (detail_id)
    REFERENCES order_details(detail_id),
    
    CONSTRAINT fk_log_employee
    FOREIGN KEY (employee_id)
    REFERENCES employees(employee_id)
);

-- chèn dữ liệu 
-- câu 1 insert
insert into products(product_id,product_name,sku_code,category,manufacture_date)
values 
(1,'Laptop Dell XPS','DELL01','Điện tử','2023-12-03'),
(2,'Bàn phím cơ','KEY02','Phụ kiện','1996-11-25'),
(3,'Chuột Logitech','LOG03','Phụ kiện','2001-07-08'),
(4,'Màn hình LG 27 inch','LG04','Điện tử','1998-01-19'),
(5,'Tai nghe Sony','SONY05','Âm thanh','2000-09-30');


insert into  employees(employee_id,full_name,role,phone_number,performance_score)
values 
(1,'Nguyễn Văn Hải','Chủ kho',0931112223,4.8),
(2,'Trần Thu Hà','Thủ kho',0932223334,5.0),
(3,'Lê Quốc Tuấn','Tài xế',0933334445,4.6),
(4,'Phạm Minh Châu','Kiểm kê',0934445556,4.9),
(5,'Hoàng Gia Bảo','Thủ kho',0935556667,4.7);

insert into  stock_orders (order_id,product_id,employee_id,order_time,quantity,status)
values 
('7001',1,1,'2024-05-20 08:00',200,'Pending'),
('7002',2,2,'2024-05-20 09:30',250,'Completed'),
('7003',3,3,'2024-05-20 10:15',300,'Pending'),
('7004',4,5,'2024-05-21 07:00',350,'Completed'),
('7005',5,4,'2024-05-21 08:45',220,'Cancelled');

insert into order_details (detail_id,order_id,storage_zone,condition_check,handling_method,detail_date)
values 
('8001','7002','Khu A1','Bao bì nguyên vẹn','Nhập kho','2024-05-20 10:00'),
('8002','7004','Khu B2','Thùng móp nhẹ','Kiểm tra kỹ + Nhập','2024-05-21 08:00'),
('8003','7001','Khu C1','Đang tháo dỡ','Phân loại','2024-05-20 09:00'),
('8004','7003','Khu A2','Chờ xe nâng','Sắp xếp pallet','2024-05-20 11:00'),
('8005','7005','Khu D1','Sai mã hàng','Trả về NCC','2024-05-21 09:00');


insert into transaction_logs (log_id,detail_id,employee_id,log_time,note)
values
(1,'8003',1,'2024-05-20 09:05','Bắt đầu dỡ hàng'),
(2,'8001',2,'2024-05-20 10:05','Hoàn tất nhập kho'),
(3,'8004',3,'2024-05-20 11:10','Đang vận chuyển nội bộ'),
(4,'8002',5,'2024-05-21 08:10','Chờ phê duyệt ngoại lệ'),
(5,'8005',4,'2024-05-21 09:05','Hủy do sai mã');

-- câu 2 
UPDATE stock_orders so
JOIN products p
ON so.product_id = p.product_id
SET so.quantity = so.quantity * 1.1
WHERE so.status = 'Completed'
AND YEAR(p.manufacture_date) < 2000;

-- câu 3
DELETE FROM transaction_logs
WHERE log_time < '2024-05-20';


-- phần 3 truy vấn cơ bản 
-- câu 1 
select full_name,role ,performance_score
from employees
where performance_score > 4.7 or role = 'Thủ kho';
-- câu 2 
select product_name ,sku_code 
from products
where  manufacture_date between '1998-01-01' and '2001-12-31' and sku_code like 'L%';

-- câu 3 
select
    order_id,
    order_time,
    quantity
from stock_orders
order by quantity desc
limit 2 offset 2;



-- phần 4 truy vấn nâng cao 
-- câu 1 
SELECT
    p.product_name,
    e.full_name,
    e.role,
    so.quantity,
    so.order_time
FROM stock_orders so
JOIN products p
ON so.product_id = p.product_id
JOIN employees e
ON so.employee_id = e.employee_id;


-- câu 2
SELECT
    e.full_name,
    SUM(so.quantity) AS total_quantity
FROM employees e
JOIN stock_orders so
ON e.employee_id = so.employee_id
WHERE so.status = 'Completed'
GROUP BY e.employee_id, e.full_name
HAVING SUM(so.quantity) > 500;


-- câu 3
SELECT
    employee_id,
    full_name,
    performance_score
FROM employees
WHERE performance_score = (
    SELECT MAX(performance_score)
    FROM employees
);


-- phần 5 
-- câu 1
create index idx_stock_orders 
on stock_orders(status,quantity);

-- câu 2 
create view view_employee_order_summary as
select
    e.full_name,
    COUNT(so.order_id) AS total_orders,
    SUM(so.quantity) AS total_quantity
from employees e
join stock_orders so
on e.employee_id = so.employee_id
where so.status != 'Cancelled'
group by e.employee_id, e.full_name;



-- phần 6 
-- câu 1

DELIMITER //
CREATE TRIGGER trg_order_completed_log
AFTER UPDATE ON stock_orders
FOR EACH ROW
BEGIN
    IF NEW.status = 'Completed'
    AND OLD.status <> 'Completed' THEN
        INSERT INTO transaction_logs
        (detail_id,employee_id,log_time,note)
        VALUES
        ((SELECT detail_id
                FROM order_details
                WHERE order_id = NEW.order_id
                LIMIT 1
            ),
            NEW.employee_id,
            NOW(),
            'Order completed'
        );
    END IF;
END //
DELIMITER ;

-- câu 2 

DELIMITER //
CREATE TRIGGER trg_increase_kpi
AFTER INSERT ON stock_orders
FOR EACH ROW
BEGIN
    IF NEW.status = 'Completed' THEN
        UPDATE employees
        SET performance_score =
            LEAST(performance_score + 0.1, 5.0)
        WHERE employee_id = NEW.employee_id;
    END IF;
END //
DELIMITER ;


-- phần 7 
-- câu 1 
DELIMITER //
CREATE PROCEDURE sp_check_productivity (IN p_employee_id INT)
BEGIN
    DECLARE total_quantity INT DEFAULT 0;
    SELECT IFNULL(SUM(quantity), 0)
    INTO total_quantity
    FROM stock_orders
    WHERE employee_id = p_employee_id
    AND status = 'Completed';
    IF total_quantity > 1000 THEN
        SELECT 'High productivity' AS result;
    ELSEIF total_quantity = 1000 THEN
        SELECT 'Target met' AS result;
    ELSE
        SELECT 'Normal' AS result;
    END IF;
END //
DELIMITER ;
-- câu 2 
DELIMITER //
CREATE PROCEDURE sp_reassign_employee (IN p_order_id INT,IN p_new_employee_id INT)
BEGIN
    DECLARE v_detail_id INT;
    -- kiểm tra lỗi 
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
    END;
    START TRANSACTION;
    -- cập nhật khi thêm 
    UPDATE stock_orders
    SET employee_id = p_new_employee_id
    WHERE order_id = p_order_id;
    -- lấy id tương ứng 
    SELECT detail_id
    INTO v_detail_id
    FROM order_details
    WHERE order_id = p_order_id;
    -- bản ghi log
    INSERT INTO transaction_logs
    (detail_id,employee_id,log_time,note)
    VALUES
    (v_detail_id,p_new_employee_id,NOW(),'Employee reassigned');
    COMMIT;

END //

DELIMITER ;



