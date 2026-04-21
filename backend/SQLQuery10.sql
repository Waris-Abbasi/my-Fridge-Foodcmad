select * from notifications
ALTER TABLE Notifications
ADD Type NVARCHAR(50),
    Recipe_Id INT NULL,
         Fridge_Id INT NULl
select * from items 
select * from users
select * from Fridge
ALTER TABLE Notifications
ALTER COLUMN Item_Id INT NULL;