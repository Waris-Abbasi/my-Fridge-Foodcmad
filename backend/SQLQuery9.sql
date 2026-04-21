ALTER TABLE ActivityLogs
ADD Recipe_Id INT NULL;
ALTER TABLE ActivityLogs
ADD CONSTRAINT FK_ActivityLogs_Recipes
FOREIGN KEY (Recipe_Id)
REFERENCES Recipes(Recipe_Id);