ALTER TABLE Users
ADD Email VARCHAR(100),
Password VARCHAR(100);
INSERT INTO Users (U_Name, Email, Password)
VALUES ('Ali', 'ali@gmail.com', '123')
select * from users
ALTER TABLE Users
ALTER COLUMN U_Name NVARCHAR(100) NULL;
select * from fridge
ALTER TABLE Fridge
DROP CONSTRAINT FK_Fridge_FridgeCat;
SELECT 
    name AS FK_Name,
    OBJECT_NAME(parent_object_id) AS Table_Name
FROM sys.foreign_keys
WHERE parent_object_id = OBJECT_ID('Fridge');
ALTER TABLE Fridge
DROP CONSTRAINT FK__Fridge__FridgeCa__6383C8BA;
ALTER TABLE Fridge
DROP COLUMN FridgeCat_Id;
ALTER TABLE Fridge
ADD Rating INT NOT NULL DEFAULT 1;
SELECT U_Id, U_Name FROM Users;
INSERT INTO Fridge (Fridge_Name, U_Id, Rating)
VALUES ('Test Fridge', 1, 3);
select * from users
INSERT INTO Fridge (Fridge_Name, U_Id, Rating)
VALUES ('Ahmed Fridge', 17, 3)
EXEC sp_helpconstraint 'Fridge';
select * from fridge