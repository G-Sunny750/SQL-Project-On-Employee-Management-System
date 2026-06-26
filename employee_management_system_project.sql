use employee_management_system;
CREATE TABLE JobDepartment (
    Job_ID INT PRIMARY KEY,
    jobdept VARCHAR(50),
    name VARCHAR(100),
    description TEXT,
    salaryrange VARCHAR(50)
);
-- Table 2: Salary/Bonus
CREATE TABLE SalaryBonus (
    salary_ID INT PRIMARY KEY,
    Job_ID INT,
    amount DECIMAL(10,2),
    annual DECIMAL(10,2),
    bonus DECIMAL(10,2),
    CONSTRAINT fk_salary_job FOREIGN KEY (job_ID) REFERENCES JobDepartment(Job_ID)
        ON DELETE CASCADE ON UPDATE CASCADE
);
-- Table 3: Employee
CREATE TABLE Employee (
    emp_ID INT PRIMARY KEY,
    firstname VARCHAR(50),
    lastname VARCHAR(50),
    gender VARCHAR(10),
    age INT,
    contact_add VARCHAR(100),
    emp_email VARCHAR(100) UNIQUE,
    emp_pass VARCHAR(50),
    Job_ID INT,
    CONSTRAINT fk_employee_job FOREIGN KEY (Job_ID)
        REFERENCES JobDepartment(Job_ID)
        ON DELETE SET NULL
        ON UPDATE CASCADE
);

-- Table 4: Qualification
CREATE TABLE Qualification (
    QualID INT PRIMARY KEY,
    Emp_ID INT,
    Position VARCHAR(50),
    Requirements VARCHAR(255),
    Date_In DATE,
    CONSTRAINT fk_qualification_emp FOREIGN KEY (Emp_ID)
        REFERENCES Employee(emp_ID)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- Table 5: Leaves
CREATE TABLE Leaves (
    leave_ID INT PRIMARY KEY,
    emp_ID INT,
    date DATE,
    reason TEXT,
    CONSTRAINT fk_leave_emp FOREIGN KEY (emp_ID) REFERENCES Employee(emp_ID)
        ON DELETE CASCADE ON UPDATE CASCADE
);

-- Table 6: Payroll
CREATE TABLE Payroll (
    payroll_ID INT PRIMARY KEY,
    emp_ID INT,
    job_ID INT,
    salary_ID INT,
    leave_ID INT,
    date DATE,
    report TEXT,
    total_amount DECIMAL(10,2),
    CONSTRAINT fk_payroll_emp FOREIGN KEY (emp_ID) REFERENCES Employee(emp_ID)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_payroll_job FOREIGN KEY (job_ID) REFERENCES JobDepartment(job_ID)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_payroll_salary FOREIGN KEY (salary_ID) REFERENCES SalaryBonus(salary_ID)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_payroll_leave FOREIGN KEY (leave_ID) REFERENCES Leaves(leave_ID)
        ON DELETE SET NULL ON UPDATE CASCADE
);


/*Analysis Questions
1. EMPLOYEE INSIGHTS
How many unique employees are currently in the system?*/
select count(distinct(emp_id)) as "Unique Employees" from employee;


/*Which departments have the highest number of employees?*/
SELECT j.jobdept, COUNT(e.emp_id) AS total_employees
FROM employee e
JOIN jobdepartment j
ON e.job_id = j.job_id
GROUP BY j.jobdept
ORDER BY total_employees DESC
limit 1;



/*What is the average salary per department?*/
select j.jobdept,avg(s.amount)as "average salary per department" from salarybonus s
join jobdepartment j
on j.job_id=s.job_id
group by j.jobdept;

/*Who are the top 5 highest-paid employees?*/
select e.emp_id,e.firstname,e.lastname,p.total_amount from employee e
join payroll p
on e.job_id = p.job_id
order by total_amount desc
limit 5;

/*What is the total salary expenditure across the company?*/
select sum(amount) as "Total_Expenditure" from salarybonus ;

/*2. JOB ROLE AND DEPARTMENT ANALYSIS
How many different job roles exist in each department?*/
SELECT j.jobdept,
       COUNT(DISTINCT e.job_id) AS total_roles
FROM employee e
JOIN jobdepartment j
ON e.job_id = j.job_id
GROUP BY j.jobdept;


/*What is the average salary range per department?*/
select j.jobdept,
min(s.amount) as "Min_Salary",
max(s.amount) as "Max_Salary",
max(s.amount)-min(s.amount)as "salary_range" 
from jobdepartment j
join salarybonus s
on j.job_id = s.job_id
group by j.jobdept;



/*Which job roles offer the highest salary?*/
select j.job_id,j.jobdept,max(s.amount)as "Highest_Salary" from salarybonus s
join jobdepartment j
on j.job_id = s.job_id
group by j.job_id,j.jobdept
order by Highest_Salary desc
limit 1;

/*Which departments have the highest total salary allocation?*/
select j.jobdept,max(s.annual)as "Highest_Salary" from salarybonus s
join jobdepartment j
on j.job_id = s.job_id
group by j.jobdept
order by Highest_Salary desc
limit 1;

/*3. QUALIFICATION AND SKILLS ANALYSIS
How many employees have at least one qualification listed?*/
select distinct(e.emp_id),e.firstname,e.lastname,count(q.requirements)as 'atleast one qualification' from qualification q
join employee e
on e.emp_id = q.emp_id
group by emp_id
having count(q.requirements)>=1;


/*Which positions require the most qualifications?*/
select q.position,count(q.requirements) as 'Most_Qualifications' from qualification q
group by position
order by count(q.requirements) desc
limit 1;

/*Which employees have the highest number of qualifications?*/
select e.emp_id,count(q.requirements) from employee e
join qualification q
on q.emp_id = e.emp_id
group by e.emp_id
order by count(q.requirements) desc
limit 1;


/*4. LEAVE AND ABSENCE PATTERNS
Which year had the most employees taking leaves?*/
SELECT 
    YEAR(date) AS year,
    COUNT(DISTINCT emp_id) AS total_employees
FROM leaves
GROUP BY YEAR(date)
ORDER BY total_employees DESC
LIMIT 1;

/*What is the average number of leave days taken by its employees per department?*/
SELECT 
    jd.jobdept AS department,
    AVG(emp_leave_count) AS avg_leave_days
FROM (
    SELECT 
        e.emp_id,
        e.job_id,
        COUNT(l.leave_id) AS emp_leave_count
    FROM employee e
    LEFT JOIN leaves l 
        ON e.emp_id = l.emp_id
    GROUP BY e.emp_id, e.job_id
) AS emp_leaves
JOIN jobdepartment jd 
    ON emp_leaves.job_id = jd.job_id
GROUP BY jd.jobdept;

/*Which employees have taken the most leaves?*/
select l.emp_id,count(l.emp_id)as 'Count_Of_Leaves' from leaves l
group by emp_id
order by Count_of_leaves desc
limit 1;

/*What is the total number of leave days taken company-wide?*/
select count(leave_id)as 'Total Leave Days' from leaves; 


/*How do leave days correlate with payroll amounts?*/
/*In most organizations:

Salary is linked to attendance / working days
More leaves → deductions applied

So, there is usually a relationship between:

Leave Days (independent variable)
Payroll Amount (dependent variable)'''*/


/*5. PAYROLL AND COMPENSATION ANALYSIS
What is the total monthly payroll processed?*/

select sum(total_amount) from payroll;


/*What is the average bonus given per department?*/
select j.jobdept as "Job_Department",avg(s.bonus) as 'Average Bonus Per Department' from salarybonus s
join jobdepartment j
on j.job_id = s.job_id
group by jobdept;


/*Which department receives the highest total bonuses?*/
select j.jobdept,sum(s.bonus) as'Highest_Total_Bonuses' from salarybonus s
join jobdepartment j
on s.job_id = j.job_id
group by j.jobdept
order by Highest_total_bonuses desc
limit 1;


/*What is the average value of total_amount after considering leave deductions?*/

SELECT 
    AVG(p.total_amount - IFNULL(l.leave_count, 0) * 500) AS avg_net_amount
FROM payroll p
LEFT JOIN (
    SELECT emp_id, COUNT(*) AS leave_count
    FROM leaves
    GROUP BY emp_id
) l
ON p.emp_id = l.emp_id;
