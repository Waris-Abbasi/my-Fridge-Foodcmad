-- =========================================
-- COMPLETE FINAL DATABASE SCRIPT (11 TABLES)
-- =========================================

-- 1️⃣ Users
CREATE TABLE Users (
    U_Id INT IDENTITY(1,1) PRIMARY KEY,
    U_Name NVARCHAR(100) NOT NULL,
    Created_At DATETIME DEFAULT GETDATE()
);

-- 2️⃣ Fridge Category (Rating Based)
CREATE TABLE FridgeCat (
    FridgeCat_Id INT IDENTITY(1,1) PRIMARY KEY,
    Rating INT NOT NULL
);

-- 3️⃣ Fridge
CREATE TABLE Fridge (
    Fridge_Id INT IDENTITY(1,1) PRIMARY KEY,
    Fridge_Name NVARCHAR(100) NOT NULL,
    U_Id INT NOT NULL,
    FridgeCat_Id INT NOT NULL,
    Created_At DATETIME DEFAULT GETDATE(),

    FOREIGN KEY (U_Id) REFERENCES Users(U_Id),
    FOREIGN KEY (FridgeCat_Id) REFERENCES FridgeCat(FridgeCat_Id)
);

-- 4️⃣ Category
CREATE TABLE Category (
    Cat_Id INT IDENTITY(1,1) PRIMARY KEY,
    Cat_Name NVARCHAR(100) NOT NULL,
    U_Id INT NOT NULL,
    Created_At DATETIME DEFAULT GETDATE(),

    FOREIGN KEY (U_Id) REFERENCES Users(U_Id)
);

-- 5️⃣ Items
CREATE TABLE Items (
    Item_Id INT IDENTITY(1,1) PRIMARY KEY,
    Item_Name NVARCHAR(100) NOT NULL,
    Quantity INT NOT NULL,
    Unit NVARCHAR(20) NOT NULL,
    Expiry_Date DATE NULL,
    Fridge_Id INT NOT NULL,
    Cat_Id INT NOT NULL,
    Created_At DATETIME DEFAULT GETDATE(),

    FOREIGN KEY (Fridge_Id) REFERENCES Fridge(Fridge_Id),
    FOREIGN KEY (Cat_Id) REFERENCES Category(Cat_Id)
);

-- 6️⃣ Fridge Item Preservation
CREATE TABLE FridgeItemPreservation (
    FridgeItemPreservation_Id INT IDENTITY(1,1) PRIMARY KEY,
    Cat_Id INT NOT NULL,
    FridgeCat_Id INT NOT NULL,
    Time_Preservation INT NOT NULL,
    Created_At DATETIME DEFAULT GETDATE(),

    FOREIGN KEY (Cat_Id) REFERENCES Category(Cat_Id),
    FOREIGN KEY (FridgeCat_Id) REFERENCES FridgeCat(FridgeCat_Id)
);

-- 7️⃣ Item Pairing / Recommendation
CREATE TABLE ItemPairs (
    Pair_Id INT IDENTITY(1,1) PRIMARY KEY,
    Base_Cat_Id INT NOT NULL,
    Recommended_Cat_Id INT NOT NULL,
    Priority INT DEFAULT 1,

    FOREIGN KEY (Base_Cat_Id) REFERENCES Category(Cat_Id),
    FOREIGN KEY (Recommended_Cat_Id) REFERENCES Category(Cat_Id)
);

-- 8️⃣ Recipes
CREATE TABLE Recipes (
    Recipe_Id INT IDENTITY(1,1) PRIMARY KEY,
    Recipe_Name NVARCHAR(150) NOT NULL,
    Created_At DATETIME DEFAULT GETDATE()
);

-- 9️⃣ Recipe Ingredients
CREATE TABLE RecipeIngredients (
    RecipeIngredient_Id INT IDENTITY(1,1) PRIMARY KEY,
    Recipe_Id INT NOT NULL,
    Cat_Id INT NOT NULL,

    FOREIGN KEY (Recipe_Id) REFERENCES Recipes(Recipe_Id),
    FOREIGN KEY (Cat_Id) REFERENCES Category(Cat_Id)
);

-- 🔟 Notifications (Expiry Alerts History)
CREATE TABLE Notifications (
    Notification_Id INT IDENTITY(1,1) PRIMARY KEY,
    U_Id INT NOT NULL,
    Item_Id INT NOT NULL,
    Message NVARCHAR(255),
    Is_Read BIT DEFAULT 0,
    Created_At DATETIME DEFAULT GETDATE(),

    FOREIGN KEY (U_Id) REFERENCES Users(U_Id),
    FOREIGN KEY (Item_Id) REFERENCES Items(Item_Id)
);

-- 1️⃣1️⃣ Multi-User Fridge Sharing
CREATE TABLE FridgeUsers (
    FridgeUser_Id INT IDENTITY(1,1) PRIMARY KEY,
    Fridge_Id INT NOT NULL,
    U_Id INT NOT NULL,
    Role NVARCHAR(50) DEFAULT 'Member',

    FOREIGN KEY (Fridge_Id) REFERENCES Fridge(Fridge_Id),
    FOREIGN KEY (U_Id) REFERENCES Users(U_Id)
);
INSERT INTO Fridge (Fridge_Name, U_Id, FridgeCat_Id)
VALUES ('My Fridge', 1, 1);

-- Add a category for user 1
INSERT INTO Category (Cat_Name, U_Id)
VALUES ('Dairy', 1)
;
-- Add fridge category
INSERT INTO FridgeCat (Rating) VALUES (5);  -- 5 star rating example
SELECT * FROM Users;
SELECT * FROM FridgeCat;
SELECT * FROM Fridge;
SELECT * FROM Category;