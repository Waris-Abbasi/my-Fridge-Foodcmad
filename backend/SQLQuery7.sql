CREATE TABLE ActivityLogs (
    LogId INT PRIMARY KEY IDENTITY,
    UserId INT FOREIGN KEY REFERENCES Users(U_Id),
    FridgeId INT FOREIGN KEY REFERENCES Fridge(Fridge_Id),
    ItemName NVARCHAR(100),
    ActionType NVARCHAR(50),
    Quantity INT,
    Item_Id INT FOREIGN KEY REFERENCES Items(Item_Id),
    Description NVARCHAR(255),
    ActionDate DATETIME DEFAULT GETDATE()
);
select * from ActivityLogs
ALTER TABLE Items
ADD IsDeleted BIT NOT NULL DEFAULT 0;
ALTER TABLE Items
ADD DeletedAt DATETIME NULL;
