SELECT * FROM Users
SELECT * FROM Fridge
SELECT * FROM Category
SELECT * FROM Fridge WHERE U_Id = 16
INSERT INTO Items
(Item_Name, Quantity, Unit, Expiry_Date, Fridge_Id, Cat_Id)
VALUES
('Milk', 2, 'Liters', '2026-03-15', 28, 1);
SELECT * FROM Items WHERE Fridge_Id = 28
-- Hassan ke fridge me ek item insert karna
INSERT INTO Items (Item_Name, Quantity, Unit, Expiry_Date, Fridge_Id, Cat_Id)
VALUES ('Milk', 2, 'Liters', '2026-03-15', 28, 1);
select* from Items
INSERT INTO Items (Item_Name, Quantity, Unit, Expiry_Date, Fridge_Id, Cat_Id, Created_At)
VALUES ('Milk', 2, 'Liters', '2026-03-15', 29, 1, GETDATE());