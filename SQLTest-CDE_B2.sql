
--Question No 1
SELECT top 5 S.CustomerID, S.Name,  Sum(SO.TotalAmount) as TotalAmountSpent FROM  Customer S
INNER JOIN salesOrder SO ON SO.CustomerID = S.CustomerID
INNER JOIN SalesOrderDetail SOD ON SOD.OrderID = SO.OrderID
group by S.CustomerID, S.Name
order by TotalamountSpent desc

--Question No 2

Select S.SupplierID, S.Name, count(DISTINCT ProductID) as ProductCount from Supplier S
Inner join purchaseOrder PO ON S.SupplierID = PO.SupplierID
Inner join purchaseOrderDetail POD ON POD.OrderID = PO.OrderID
group by S.SupplierID, S.Name
having count(ProductID) > 10

--Question No 3
select 
P.ProductID, 
P.Name, 
Count(Quantity) as TotalOrderQuantity 
from product P
Inner join SalesOrderDetail SOD on SOD.ProductID = P.ProductID

where NOT EXISTS (Select * from ReturnDetail RD
where RD.ProductID = P.productID
)
group by P.ProductID, 
P.Name

Q4. For each category, find the most expensive product.
Display CategoryID, CategoryName, ProductName, and Price. 
Use a subquery to get the max price per category.


SELECT c.CategoryID, c.name CategoryName, p.name ProductName, p.Price
FROM Category c
Inner JOIN
Product p ON c.CategoryID = p.CategoryID
WHERE p.Price IN (SELECT MAX(Price) FROM Product WHERE CategoryID = c.CategoryID GROUP BY CategoryID);


--Question 5

SELECT SOD.orderID, C.Name customerName, P.Name AS productName, Cg.Name AS categoryName, S.Name SupplierName, SOD.Quantity FROM SalesOrder SO
Inner join Customer C on C.CustomerID = SO.CustomerID
Inner join SalesOrderdetail SOD on SOD.orderID = SO.OrderID
Inner join product p on p.productID = SOD.ProductID
Inner Join Category Cg on cg.CategoryID = p.CategoryID
Inner join purchaseOrderDetail pod on pod.productID = p.productID
Inner join purchaseOrder po on po.orderID = pod.orderID
Inner join supplier S ON S .SupplierID = PO.SupplierID

--Question 6
SELECT s.ShipmentID,l.Name WareHouseName,e.Name ManagerName,p.Name ProductName,
sd.Quantity QuantityShipped,s.TrackingNumber FROM Shipment S
INNER JOIN ShipmentDetail SD ON S.ShipmentID=sd.ShipmentID
INNER JOIN Warehouse W ON W.WarehouseID=s.WarehouseID
INNER JOIN Location L ON L.LocationID=w.LocationID
INNER JOIN Product P ON P.ProductID=sd.ProductID
INNER JOIN Employee E ON E.EmployeeID=w.ManagerID

--Question 7


SELECT ab.CustomerID,ab.CustomerName,ab.OrderID,ab.TotalAmount FROM (
SELECT RANK () OVER ( PARTITION BY c.customerID ORDER BY so.TotalAmount DESC) rank_no  ,c.CustomerID,c.Name CustomerName,so.OrderID,
so.TotalAmount
FROM Customer C 
INNER JOIN SalesOrder SO ON SO.CustomerID=c.CustomerID
) ab where ab.rank_no <=3

--Question 8

--Q8. For each product, show its sales history with the previous 
--and next sales quantities (based on order date). Display ProductID, 
--ProductName, OrderID, OrderDate, Quantity, PrevQuantity, and NextQuantity.

SELECT P.ProductID, P.Name ProductName, SO.OrderID, SO.OrderDate, SOD.Quantity,
LAG(SOD.Quantity, 1) OVER (PARTITION BY P.ProductID ORDER BY SO.OrderDate) AS PrevQuantity,
LEAD(SOD.Quantity, 1) OVER (PARTITION BY P.ProductID ORDER BY SO.OrderDate) AS NextQuantity
FROM Product P
INNER JOIN SalesOrderDetail SOD ON SOD.ProductID = P.ProductID
INNER JOIN SalesOrder SO ON SO.OrderID = SOD.OrderID
INNER JOIN Customer C ON C.CustomerID = SO.CustomerID

--Question NO 9
CREATE VIEW vw_CustomerOrderSummary
AS
SELECT c.CustomerID,c.Name CustomerName,
COUNT(so.OrderID) TotalOrder,
SUM(so.TotalAmount) TotalAmountSpent,
MAX(so.OrderDate) LastOrderDate
FROM Customer C
INNER JOIN SalesOrder SO ON SO.CustomerID=C.CustomerID
GROUP BY c.CustomerID,c.Name

Q10. Write a stored procedure sp_GetSupplierSales that takes a SupplierID as input and returns the total sales amount for all products supplied by that supplier.

ALTER PROC sp_GetSupplierSales
@SupplierID INT 
AS
BEGIN

SELECT sum(TotalAmount)TotalSalesAmount FROM SalesOrderDetail so
where exists(
SELECT 1 FROM PurchaseOrderDetail pod
INNER JOIN PurchaseOrder po on po.OrderID=pod.OrderID
where pod.ProductID=so.ProductID
and po.SupplierID=@SupplierID
)

END

exec sp_GetSupplierSales 3




