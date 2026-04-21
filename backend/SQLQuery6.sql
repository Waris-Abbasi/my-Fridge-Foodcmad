ALTER TABLE Items
ADD IsFreezer BIT DEFAULT 0;
ALTER TABLE RecipeIngredients
ADD Quantity DECIMAL(6,2) NOT NULL,   -- numeric quantity for 1 person
    Unit NVARCHAR(20) NOT NULL;    
    ALTER TABLE Recipes
ADD Fridge_Id INT NOT NULL;
ALTER TABLE Recipes
ADD CONSTRAINT FK_Recipes_Fridge
FOREIGN KEY (Fridge_Id) REFERENCES Fridge(Fridge_Id);
INSERT INTO Recipes (Recipe_Name, Fridge_Id)
VALUES ('Chicken Biryani', 29);

INSERT INTO Recipes (Recipe_Name, Fridge_Id)
VALUES ('Chicken Karahi', 29);

INSERT INTO Recipes (Recipe_Name, Fridge_Id)
VALUES ('Omelette', 28);

INSERT INTO Recipes (Recipe_Name, Fridge_Id)
VALUES ('Vegetable Pulao', 28);

select * from Fridge
select* from Category
select* from Users
SELECT Recipe_Id, Recipe_Name, Fridge_Id
FROM Recipes;
select * from RecipeIngredients
