create database session7;
use session7;

create table customers (
	customer_id int primary key,
    customer_name varchar(255) not null,
    email varchar(255) not null unique
);

create table orders (
	order_id int primary key,
    customer_id int,
    foreign key (customer_id) references customers (customer_id),
    order_date date not null,
    total_amount decimal(11,2) not null
);

INSERT INTO customers VALUES
(1, 'Nguyen Van An', 'an.nguyen@example.com'),
(2,'Tran Thi Binh', 'binh.tran@example.com'),
(3,'Le Minh Tuan', 'tuan.le@example.com'),
(4,'Pham Hoang Nam', 'nam.pham@example.com'),
(5,'Do Thi Lan', 'lan.do@example.com'),
(6,'Vu Quang Huy', 'huy.vu@example.com'),
(7,'Nguyen Mai Chi', 'chi.nguyen@example.com');


INSERT INTO orders VALUES
(1,1, '2024-01-05', 12500000),
(2,2, '2024-01-05', 9800000),
(3,3, '2024-01-10', 3500000),
(4,1, '2024-01-12', 2100000),
(5,4, '2024-01-15', 750000),
(6,5, '2024-01-18', 1920000),
(7,7, '2024-01-20', 2840000);
-- ls1
select customer_name
from customers
where customer_id in (select customer_id from orders);

create table products (
	product_id int primary key,
    product_name varchar(255) not null,
    price decimal(11,2) not null check(price>0)
);

create table order_items (
	primary key (order_id,product_id),
	order_id int,
    foreign key (order_id) references orders(order_id),
    product_id int,
    foreign key (product_id) references products (product_id),
	quantity int not null check(quantity >=0)
);

INSERT INTO products (product_id, product_name, price) VALUES
(1, 'Laptop Dell Inspiron 15', 18500000.00),
(2, 'Chuột Logitech M331', 320000.00),
(3, 'Bàn phím cơ AKKO 3087', 1650000.00),
(4, 'Màn hình Samsung 24 inch', 3450000.00),
(5, 'Tai nghe Sony WH-CH510', 1490000.00),
(6, 'Ổ cứng SSD Kingston 500GB', 1750000.00),
(7, 'USB SanDisk 32GB', 220000.00);


INSERT INTO order_items (order_id, product_id, quantity) VALUES
(1, 1, 1),
(1, 2, 2),
(2, 3, 1),
(2, 7, 3),
(3, 4, 1),
(3, 2, 1),
(4, 6, 2),
(5, 5, 1),
(6, 1, 1),
(7, 3, 2);
-- ls2
select product_name
from products
where product_id in (select product_id from order_items);
-- ls3
select * from orders
where total_amount > (select avg(total_amount) from orders);

-- ls4
select c.customer_name,(select count(*) 
from orders o
where o.customer_id = c.customer_id) as 'So don hang'
from customers c;

-- ls5 
select customer_id,customer_name
from customers
where customer_id in (select customer_id
    from (
        select 
            customer_id,
            sum(total_amount) as total_spent
        from orders
        group by customer_id
    ) t
    where total_spent = (select max(total_spent)
        from (select customer_id,sum(total_amount) as total_spent
            from orders
            group by customer_id
        ) m
    )
);

-- ls6
select (select customer_name 
     from customers c 
     where c.customer_id = o.customer_id) as customer_name,
    o.customer_id,
    sum(o.total_amount) as total_spent
from orders o
group by o.customer_id
having sum(o.total_amount) > (select avg(total_spent)
    from (
        select customer_id,sum(total_amount) as total_spent
        from orders
        group by customer_id
    ) t
);

