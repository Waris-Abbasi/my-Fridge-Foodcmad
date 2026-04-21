SELECT * FROM Category
INSERT INTO Category (Cat_Name) VALUES ('Fruit');
INSERT INTO Category (Cat_Name) VALUES ('Vegetable');
INSERT INTO Category (Cat_Name) VALUES ('Meat');
INSERT INTO Category (Cat_Name) VALUES ('Frozen');
ALTER TABLE Category DROP COLUMN U_Id;
EXEC sp_help 'Category';
ALTER TABLE Category
ALTER COLUMN U_Id INT NULL;
SELECT * FROM Items
