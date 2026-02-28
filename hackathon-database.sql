CREATE DATABASE sdg;
USE sdg;

CREATE TABLE civil_table (
    id INT PRIMARY KEY AUTO_INCREMENT,
    ngo_name VARCHAR(200),
    email VARCHAR(150),
    password VARCHAR(100)
);

CREATE TABLE ministry_table (
    id INT PRIMARY KEY AUTO_INCREMENT,
    ministry_name VARCHAR(200),
    email VARCHAR(150),
    password VARCHAR(100)
);

CREATE TABLE researcher_table (
    id INT PRIMARY KEY AUTO_INCREMENT,
    researcher_name VARCHAR(200),
    email VARCHAR(150),
    password VARCHAR(100)
);

CREATE TABLE sdg_documents (
    id INT PRIMARY KEY AUTO_INCREMENT,
    uploaded_by VARCHAR(200),
    user_type VARCHAR(50),        
    state VARCHAR(100),
    district VARCHAR(100),
    sdg_goal VARCHAR(200),        
    submission_date DATE
);
ALTER TABLE sdg_documents
ADD COLUMN file_name VARCHAR(255);
ALTER TABLE sdg_documents
ADD COLUMN file_path VARCHAR(500);

CREATE TABLE sdg_goals(
id INT PRIMARY KEY AUTO_INCREMENT,
sdg_name VARCHAR(100)
);

INSERT INTO ministry_table (ministry_name, email, password)
VALUES 
('Ministry of Home Affairs', 'home@gov.in', 'home@123'),
('Ministry of Defence', 'defence@gov.in', 'defence@123'),
('Ministry of Finance', 'finance@gov.in', 'finance@123'),
('Ministry of External Affairs', 'eam@gov.in', 'eam@123'),
('Ministry of Education', 'education@gov.in', 'education@123'),
('Ministry of Health & Family', 'healthfamily@gov.in', 'healthfamily@123'),
('Ministry of Railways', 'railway@gov.in', 'railway@123'),
('Ministry of Agriculture', 'agriculture@gov.in', 'agriculture@123');


INSERT INTO sdg_goals(sdg_name) VALUES 
('No Poverty'),
('Zero Hunger'),
('Good Health and Well-being'),
('Quality Education'),
('Gender Equality'),
('Clean Water and Sanitation'),
('Affordable and Clean Energy'),
('Decent Work and Economic Growth'),
('Industry, Innovation and Infrastructure'),
('Reduced Inequalities'),
('Sustainable Cities and Communities'),
('Responsible Consumption and Production'),
('Climate Action'),
('Life Below Water'),
('Life on Land'),
('Peace, Justice and Strong Institutions'),
('Partnerships for the Goals');

select * from ministry_table;
select * from civil_table;
select * from researcher_table;
select * from sdg_goals;
select * from sdg_documents;
SHOW TABLES;

