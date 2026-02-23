--Books table
drop table if exists books;
create table books(
	Book_ID	serial	primary key,
	Title	varchar(100),	
	Author	varchar(100),	
	Genre	varchar(50),	
	Published_Year	int,	
	Price	numeric(10,2),	
	Stock	int	
);
copy Books(Book_ID, Title, Author, Genre, Published_Year, Price, Stock)     
from ‪‪'C:/Users/vaish/OneDrive/Documents/librarysql/Books.csv'
delimiter ','
csv header;
--Customers table
drop table if exists customers;
create table customers(
	Customer_ID	serial	primary key,
	Customer_name	varchar(100),	
	Email	varchar(100),	
	Phone	varchar(10),	
	City	varchar(50),	
	Country	varchar(150)	
);
copy Customers(Customer_ID, Customer_name, Email, Phone, City, Country) 
from 'C:/Users/vaish/OneDrive/Documents/librarysql/Customers.csv' 
delimiter ','
csv header;
--Orders table
drop table if exists orders;
create table orders(
	Order_ID	serial	primary key,	
	Customer_ID	int	references	Customers(Customer_ID),
	Book_ID	int	references	Books(Book_ID),
	Order_Date	date,		
	Quantity	int,		
	Total_Amount	numeric(10,2)		
);
copy Orders(Order_ID, Customer_ID, Book_ID, Order_Date, Quantity, Total_Amount) 
from 'C:/Users/vaish/OneDrive/Documents/librarysql/Orders.csv' 
delimiter ','
csv header;

select * from Books;
select * from customers;
select * from orders;

-- 1) Retrieve all books in the "Fiction" genre:
select * from books 
where genre='Fiction';

-- 2) Find books published after the year 1950:
select * from books
where published_year>1950;

-- 3) List all customers from the Canada:
select * from customers
where country='Canada';

-- 4) Show orders placed in November 2023:
select * from orders
where order_date between '2023-01-01' and '2023-11-30';

-- 5) Retrieve the total stock of books available:
select sum(stock) as total_stock from books;            --aggregate function

-- 6) Find the details of the most expensive book:
select * from books order by price desc limit 1;        --order by & limit

-- 7) Show all customers who ordered more than 1 quantity of a book:
-- select * from orders                  --if we dont want customer name or any more details
-- where quantity>1;

select c.customer_name,c.customer_id,o.order_id,o.customer_id,o.book_id,o.quantity,o.total_amount     --conditional join to get more details
from customers c
JOIN
orders o
on c.customer_id=o.customer_id
where quantity>1;

-- 8) Retrieve all orders where the total amount exceeds $20:
select * from orders where total_amount>20;

-- 9) List all genres available in the Books table:
select distinct(genre) as genre_list from books;          --distinct

-- 10) Find the book with the lowest stock:
select * from books order by stock limit 5;

-- 11) Calculate the total revenue generated from all orders:
select sum(total_amount) from orders as total_revenue;

-- Advanced Questions : 

-- 1) Retrieve the total number of books sold for each genre:
select b.genre, sum(o.quantity) as total_books_sold                   --GROUP BY- to get the total of the whole group altogether
from orders o
JOIN 
books b
on b.book_id=o.book_id
group by b.genre;

-- 2) Find the average price of books in the "Fantasy" genre:
select genre, avg(price) as avg_price from books
where genre='Fantasy'
group by genre;

-- 3) List customers who have placed at least 2 orders:
select o.customer_id, c.customer_name, count(o.order_id) as no_of_orders
from customers c
JOIN
orders o
on c.customer_id=o.customer_id
group by o.customer_id,c.customer_name
having count(o.order_id)>=2;

-- 4) Find the most frequently ordered book:
select b.title, b.genre, count(o.order_id) as no_of_orders          --join, group by, order by
from orders o
join books b
on o.book_id=b.book_id
group by o.book_id, b.title, b.genre
order by no_of_orders desc;

-- 5) Show the top 3 most expensive books of 'Fantasy' Genre :
select * from books
where genre='Fantasy'
order by price desc limit 3;

-- 6) Retrieve the total quantity of books sold by each author:
select distinct(b.author),sum(o.quantity) as total_quantity
from books b
join
orders o
on b.book_id=o.book_id
group by b.author;

-- 7) List the cities where customers who spent over $30 are located:
select c.city, o.total_amount
from customers c
join 
orders o
on c.customer_id=o.customer_id
where o.total_amount>30;

-- 8) Find the customer who spent the most on orders:
select c.customer_id,c.customer_name, sum(o.total_amount) as total_amount_spent
from customers c
join
orders o
on c.customer_id=o.customer_id
group by c.customer_id, c.customer_name
order by total_amount_spent desc limit 1;

--9) Calculate the stock remaining after fulfilling all orders:
select b.book_id,b.title,b.stock, coalesce(sum(o.quantity),0) as orders_placed,        --COALESCE - to deal with the null values 
		(stock-coalesce(sum(o.quantity),0)) as remaining_stock
from books b
left join
orders o
on b.book_id=o.book_id
group by b.book_id
order by b.book_id asc;





