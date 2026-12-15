-- task 1
create database amazon_fresh;
use amazon_fresh;
DESCRIBE customers;
DESCRIBE suppliers;
DESCRIBE products;
DESCRIBE orders;
DESCRIBE order_details;
DESCRIBE reviews;
SET SQL_SAFE_UPDATES = 0;
UPDATE products p
JOIN (
    SELECT ProductID, ROW_NUMBER() OVER (ORDER BY ProductID) AS rn
    FROM products
) pr ON p.ProductID = pr.ProductID
JOIN (
    SELECT SupplierID, ROW_NUMBER() OVER (ORDER BY SupplierID) AS rn
    FROM suppliers
) sr ON ((pr.rn - 1) % (SELECT COUNT(*) FROM suppliers)) + 1 = sr.rn
SET p.SupplierID = sr.SupplierID;
SET SQL_SAFE_UPDATES = 1;
ALTER TABLE products
ADD CONSTRAINT fk_products_suppliers
FOREIGN KEY (SupplierID) REFERENCES suppliers(SupplierID);
ALTER TABLE orders
ADD CONSTRAINT fk_orders_customers
FOREIGN KEY (CustomerID) REFERENCES customers(CustomerID);
ALTER TABLE order_details
ADD CONSTRAINT fk_orderdetails_orders
FOREIGN KEY (OrderID) REFERENCES orders(OrderID);
ALTER TABLE order_details
ADD CONSTRAINT fk_orderdetails_products
FOREIGN KEY (ProductID) REFERENCES products(ProductID);
ALTER TABLE reviews
ADD CONSTRAINT fk_reviews_customers
FOREIGN KEY (CustomerID) REFERENCES customers(CustomerID);
ALTER TABLE reviews
ADD CONSTRAINT fk_reviews_products
FOREIGN KEY (ProductID) REFERENCES products(ProductID);
ALTER TABLE reviews
ADD CONSTRAINT fk_reviews_products
FOREIGN KEY (ProductID) REFERENCES products(ProductID);
SELECT 
    table_name, 
    constraint_name, 
    column_name, 
    referenced_table_name, 
    referenced_column_name
FROM information_schema.key_column_usage
WHERE table_schema = 'amazon_fresh' 
  AND referenced_table_name IS NOT NULL;
  
-- task 3.fetch all data from certain category
select * from customers where city ='East Ronald';
select * from products where category='Fruits';

-- task4: DDL & CONSTRAINTS (RECREATE CUSTOMER)
drop table if  exists customer_ddl_demo;

create table customers_ddl_demo (
CustomerID varchar(36) primary key,
    Name varchar(100) unique,
    Age int not null check (Age > 18),
    Gender varchar(20),
    City varchar(100),
    State varchar(100),
    Country varchar(100),
    SignupDate date,
    PrimeMember varchar(10));
describe customers_ddl_demo;
show create table customers_ddl_demo;

-- task5.insert 3 rows into products
insert into products (ProductID,ProductName,Category,SubCategory,PricePerUnit,StockQuantity,SupplierID)
values
('prod-demo-001', 'Organic Alphonso Mango', 'Fruits', 'Sub-Fruits-1', 250.00, 120, (SELECT SupplierID FROM suppliers LIMIT 1)),
('prod-demo-002', 'Fresh Baby Spinach', 'Vegetables', 'Sub-Vegetables-1', 60.00, 200, (SELECT SupplierID FROM suppliers LIMIT 1)),
('prod-demo-003', 'Whole Wheat Sourdough', 'Bakery', 'Sub-Bakery-1', 140.00, 85, (SELECT SupplierID FROM suppliers LIMIT 1));
 select * from products where ProductID like 'prod-demo-%';
 
 -- task6.update stock quantity by productid
 update products
 set stockquantity = 175
 where productID ='prod-demo-001';
 
 select ProductID,ProductName,StockQuantity from Products where ProductID='prod-demo-001';
 
 -- task7. delete a supplier by city
insert into suppliers (SupplierID, SupplierName, ContactPerson, Phone, City, State)
VALUES ('supp-demo-001', 'FreshFarm Demo Traders', 'Arun Kumar', '9876543210', 'Pollachi', 'Tamil Nadu');
set sql_safe_updates = 0;
delete from suppliers
where city = 'pollachi';
set sql_safe_updates =1;
select * from suppliers where city ='pollachi';

-- task8. sql constarints (check& default)
alter table reviews
add constraint chk_reviews_rating
check (rating between 1 and 5);
alter table customers 
modify column PrimeMember varchar(10) default 'no';

show create table reviews;
describe customers;

-- task9. clause and aggregations
select * from orders where orderdate>'2024-01-01';
select p.productID,p.productname,round(avg(r.rating),2) as averagerating,
count(r.reviewID) as totalreviews from products p
join reviews r on p.productID=r.productID
group by p.productID,p.productname having avg(r.rating)>4
order by averagerating desc;
select p.productID,p.productname,p.category,sum(od.quantity) as  totalunitsold,
sum((od.quantity * od.unitprice)-od.discount) as totalsales from products p
join order_details od on p.productID=od.ProductID
group by p.productID,p.productname,p.category
order by totalsales desc;

-- task10. identifying high-value customers
select c.customerID,c.name,c.city,count(o.orderID) as Totalorders,
sum(o.orderamount) as totalspending,
dense_rank() over (order by sum(o.orderamount) desc) as sependingrank from customers c
join orders o on c.customerID =o.customerID
group by c.customerID,c.name,c.city
order by totalspending desc;

-- task 11. complex aggregation and joins
select o.orderID,o.orderdate,
sum((od.quantity * od.unitprice) - od.discount) as totalorderrevenue from orders o
join order_details od on o.orderID = od.orderID
group by o.orderID,o.orderdate
order by totalorderrevenue desc;

select c.customerID,c.name,c.city,count(o.orderID) as ordersplaced from customers c
join orders o on c.customerID = o.customerID where o.orderdate between '2025-01-01' and '2025-01-31'
group by c.customerID,c.name,c.city
order by ordersplaced desc;

select s.supplierID,s.suppliername,s.city,
count(p.productID) as productcount,
sum(p.stockquantity) as totalstock from suppliers s
join products p on s.supplierID =p.supplierID
group by s.supplierID,s.suppliername,s.city
order by totalstock desc limit 1;

-- task.12 normalize products table to 3nf

create table product_categories (
CategoryID int not null auto_increment primary key,
    Category varchar(100) not null,
    SubCategory varchar(100) not null,
    unique key (Category, SubCategory));
    
insert into product_categories (category,subcategory)
select distinct category,subcategory from products
order by category,subcategory;    
    
alter table products
add column categoryID int;
set sql_safe_updates = 0;
update products p
join product_categories pc on p.category =pc.category and p.subcategory = pc.subcategory
set p.categoryID = pc.CategoryID;
set sql_safe_update = 1; 

alter table products
add constraint fk_products_categories
foreign key (categoryID) references product_categories(CategoryID);
alter table products
drop column category,
drop column subcategory;
select * from product_categories;
describe products;

-- task13.subqueries and nested qureies
select p.productID,p.ProductName,pc.category,sales_sub.totalrevenue from products p
join product_categories pc on p.categoryID=pc.categoryID
join( select productID,sum((quantity * unitprice) - discount) as totalrevenue from order_details
group by productID) as sales_sub on p.productID = sales_sub.productID order by sales_sub.totalrevenue desc limit 3;
 
select customerID,name,city,state,primemember from customers where customerID not in(
select distinct customerID from orders where customerID is not null);

-- task14. real-world business insights
select City,State,COUNT(CustomerID) as TotalCustomers,
sum(case when PrimeMember = 'Yes' then 1 else 0 end) as PrimeMemberCount,
round((sum(case when PrimeMember = 'Yes' then 1 else 0 end) * 100.0) / COUNT(CustomerID), 2) as PrimePercentage from customers
group by City, State
having PrimeMemberCount > 0
order by PrimeMemberCount desc, PrimePercentage desc limit 10;

select pc.Category,count(od.OrderDetailID) AS TimesOrdered,
sum(od.Quantity) as TotalUnitsSold from order_details od
join products p on od.ProductID = p.ProductID
join product_categories pc on p.CategoryID = pc.CategoryID
group by pc.Category
order by TimesOrdered desc limit 3;

SELECT o.OrderID,c.Name AS CustomerName,c.City,o.OrderDate,
SUM(od.Quantity) AS TotalItemsInOrder,
SUM((od.Quantity * od.UnitPrice) - od.Discount) AS OrderRevenue from orders o
join customers c on o.CustomerID = c.CustomerID
join order_details od on o.OrderID = od.OrderID
group by o.OrderID, c.Name, c.City, o.OrderDate having SUM(od.Quantity) > 10 order by TotalItemsInOrder desc;















































