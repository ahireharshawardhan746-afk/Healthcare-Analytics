 -- ==============================================================================================
-- Patient Count by Gender
 -- ==============================================================================================
 
SELECT 
    gender, COUNT(*) gender_count
FROM
    patients
GROUP BY gender
ORDER BY gender_count DESC;

 -- ==============================================================================================
-- Doctors Above 15 Years Experiance .
 -- ==============================================================================================

SELECT 
    first_name, last_name, years_experience
FROM
    doctors
WHERE
    years_experience > 15
ORDER BY years_experience DESC;

 -- ==============================================================================================
-- Appointment Status Tracking :Count of Each Status
 -- ==============================================================================================

SELECT 
    status, COUNT(*) AS status_count
FROM
    appointments
GROUP BY status
ORDER BY status_count DESC;

 -- ==============================================================================================
-- Successful Revenue: Calculating Revenue Where Status Is 'Paid'.
 -- ==============================================================================================
 
 
SELECT 
    b.payment_status, ROUND(SUM(b.amount), 2) revenue
FROM
    billing b
WHERE
    b.payment_status = 'Paid';


 -- ==============================================================================================
-- All Unique Insurance Providers 
 -- ==============================================================================================
SELECT DISTINCT
    insurance_provider
FROM
    patients;

 -- ==============================================================================================
-- High-Cost Treatments: cost more than $10,000, ordered by cost from highest to lowest.
 -- ==============================================================================================

SELECT 
    *
FROM
    treatments
WHERE
    cost > 10000
ORDER BY cost DESC;


 -- ==============================================================================================
-- Branch Locations
 -- ==============================================================================================
 
SELECT DISTINCT
    hospital_branch
FROM
    doctors;

 -- ==============================================================================================
-- Failed Payments
 -- ==============================================================================================
 
SELECT 
    payment_status, COUNT(*) AS count
FROM
    billing
WHERE
    payment_status = 'Failed';

 -- ==============================================================================================





 -- ==============================================================================================
-- Doctor Workload: Appointments Per Doctor
 -- ==============================================================================================


SELECT 
    CONCAT(d.first_name, ' ', d.last_name) AS dr_name,
    COUNT(*) AS appointment_count
FROM
    doctors d
        JOIN
    appointments a ON a.doctor_id = d.doctor_id
GROUP BY dr_name
ORDER BY appointment_count DESC;


 -- ==============================================================================================
-- Patient Treatment History
 -- ==============================================================================================
 
 
SELECT 
    CONCAT(p.first_name, ' ', p.last_name) AS name,
    t.treatment_type,
    t.cost
FROM
    patients p
        JOIN
    billing b ON p.patient_id = b.patient_id
        JOIN
    treatments t ON b.treatment_id = t.treatment_id;


 -- ==============================================================================================
-- Most Popular Specialization: most number of appointments
 -- ==============================================================================================
 
 
SELECT 
    d.specialization, COUNT(*) patient_count
FROM
    doctors d
        JOIN
    appointments a ON a.doctor_id = d.doctor_id
GROUP BY specialization order by patient_count desc limit 1 ;


 -- ==============================================================================================
-- Branch Wise Revenue
 -- ==============================================================================================
 
 
SELECT 
    d.hospital_branch, SUM(b.amount) AS revenue
FROM
    doctors d
        JOIN
    appointments a ON a.doctor_id = d.doctor_id
        JOIN
    billing b ON b.patient_id = a.patient_id
        JOIN
    treatments t ON t.treatment_id = b.treatment_id
GROUP BY hospital_branch;


 -- ==============================================================================================
-- Insurance Preferences: For each insurance provider, find the most common payment_method used and the total amount billed to them.
 -- ==============================================================================================
 
 
select insurance_provider ,
	payment_method ,
	revenue 
 from 
	(select 
		p.insurance_provider , 
        b.payment_method , 
        round(sum(b.amount),2) as revenue,
        rank() over(partition by insurance_provider order by round(sum(b.amount),2) desc) as ranks 
        from patients p join billing b on p.patient_id = b.patient_id 
        group by p.insurance_provider , b.payment_method 
        order by insurance_provider,revenue desc) t 
where ranks = 1
order by revenue desc;


 -- ==============================================================================================
-- Unassigned Treatments 
 -- ==============================================================================================
 
 
SELECT 
    t.treatment_id, b.patient_id
FROM
    treatments t
        LEFT JOIN
    billing b ON t.treatment_id = b.treatment_id
WHERE
    t.treatment_id IS NULL
        OR b.patient_id IS NULL;


 -- ==============================================================================================
-- Average Cost per Treatment Type
 -- ==============================================================================================
 
 
SELECT 
    treatment_type, ROUND(AVG(cost), 2) AS avg_cost
FROM
    treatments
GROUP BY treatment_type
ORDER BY avg_cost DESC;


 -- ==============================================================================================
-- Age Group Demographics and Senior Citizen Patients
 -- ==============================================================================================
 
 
SELECT 
    CONCAT(first_name, ' ', last_name) AS name,
    TIMESTAMPDIFF(YEAR,
        date_of_birth,
        CURDATE()) AS age
FROM
    patients
WHERE
    (TIMESTAMPDIFF(YEAR,
        date_of_birth,
        CURDATE())) > 60
ORDER BY age DESC ;


 -- ==============================================================================================
-- Top Spending Patients
 -- ==============================================================================================
 
 
SELECT 
    CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
    ROUND(SUM(b.amount), 2) total_bill
FROM
    patients p
        JOIN
    billing b ON p.patient_id = b.patient_id
GROUP BY patient_name
ORDER BY total_bill DESC
LIMIT 5;


 -- ==============================================================================================
-- Doctor Email Directory by Branch
 -- ==============================================================================================
 
 
SELECT 
    hospital_branch,
    CONCAT(first_name, ' ', last_name) AS dr_name,
    email
FROM
    doctors
ORDER BY hospital_branch ;


 -- ==============================================================================================
-- Monthly Revenue Growth
 -- ==============================================================================================
 
 
SELECT
    month,
    revenue,
    ROUND(
        ((revenue - LAG(revenue) OVER (ORDER BY month_no))
        / LAG(revenue) OVER (ORDER BY month_no)) * 100,
        2
    ) AS mom_growth
FROM (
    SELECT
        MONTH(bill_date) AS month_no,
        MONTHNAME(bill_date) AS month,
        ROUND(SUM(amount), 2) AS revenue
    FROM billing
    GROUP BY month_no, month
) t;


 -- ==============================================================================================
-- Patients With Payment Status = 'No-show' or 'Cancelled' more than twice.
 -- ==============================================================================================
 
 
WITH not_attendees AS (
    SELECT
        p.patient_id,
        CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
        COUNT(*) AS no_appointments
    FROM patients p
    JOIN appointments a
        ON p.patient_id = a.patient_id
    WHERE a.status IN ('No-show', 'Cancelled')
    GROUP BY p.patient_id, p.first_name, p.last_name
)
SELECT *
FROM not_attendees
WHERE no_appointments > 2;


 -- ==============================================================================================
-- Doctor Utilization Share: Within each specialization , share of appointments handled by each individual doctor relative to their peers.
 -- ==============================================================================================
 
 
SELECT
    doctor_name,
    specialization,
    appointments,
    ROUND(
        appointments * 100.0 /
        SUM(appointments) OVER(PARTITION BY specialization),
        2
    ) AS utilization_share
FROM (
    SELECT
        d.doctor_id,
        CONCAT(d.first_name, ' ', d.last_name) AS doctor_name,
        d.specialization,
        COUNT(*) AS appointments
    FROM doctors d
    JOIN appointments a
        ON d.doctor_id = a.doctor_id
    GROUP BY d.doctor_id, d.first_name, d.last_name, d.specialization
) t
ORDER BY specialization, utilization_share DESC;


 -- ==================================================================================================================================================
-- Outstanding Debt : patients who have 'Pending' or 'Failed' payments where the bill date is older than 30 days from the latest date in the dataset.
 -- ==================================================================================================================================================
 
 
WITH outstanding_bills AS (
    SELECT
        p.patient_id,
        CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
        b.bill_date,
        b.amount,
        b.payment_status
    FROM patients p
    JOIN billing b
        ON p.patient_id = b.patient_id
    WHERE b.payment_status IN ('Pending', 'Failed')
      AND TIMESTAMPDIFF(
            DAY,
            b.bill_date,
            (SELECT MAX(bill_date) FROM billing)
          ) > 30
)
SELECT
    ROUND(SUM(amount), 2) AS outstanding_debt
FROM outstanding_bills;


 -- ==============================================================================================
-- Patient Value Segmentation : According to total bill wise patient segmentation
 -- ==============================================================================================
 
 
WITH bill AS (
    SELECT
        p.patient_id,
        CONCAT(p.first_name, " ", p.last_name) AS patient_name,
        ROUND(SUM(b.amount), 2) AS total_bill
    FROM patients p
    JOIN billing b
        ON b.patient_id = p.patient_id
    GROUP BY p.patient_id, patient_name
)
SELECT
    patient_name,
    total_bill,
    CASE
        WHEN total_bill > 15000 THEN 'High Value'
        WHEN total_bill > 10000 THEN 'Medium Value'
        ELSE 'Low Value'
    END AS customer_segment
FROM bill;

 -- ================================================================================================================================
-- First vs. Return Visits: very first appointment date and the most recent appointment date for every patient to analyze retention.
 -- ================================================================================================================================
 
 
SELECT
    p.patient_id,
    CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
    MIN(a.appointment_date) AS first_appointment,
    MAX(a.appointment_date) AS recent_appointment,
    DATEDIFF(
        MAX(a.appointment_date),
        MIN(a.appointment_date)
    ) AS retention_days
FROM patients p
JOIN appointments a
    ON p.patient_id = a.patient_id
GROUP BY
    p.patient_id,
    p.first_name,
    p.last_name
ORDER BY retention_days DESC;


 -- ==========================================================================================================
-- Most Lucrative Specialization per Branch: highest total revenue for each hospital branch by specialization
 -- ==========================================================================================================
 
 
WITH most_revenue AS (
    SELECT
        d.hospital_branch,
        d.specialization,
        ROUND(SUM(b.amount),2) AS revenue,
        DENSE_RANK() OVER(
            PARTITION BY d.hospital_branch
            ORDER BY SUM(b.amount) DESC
        ) AS ranking
    FROM doctors d
    JOIN appointments a
        ON d.doctor_id = a.doctor_id
    JOIN billing b
        ON a.patient_id = b.patient_id
    GROUP BY
        d.hospital_branch,
        d.specialization
)
SELECT
    hospital_branch,
    specialization,
    revenue
FROM most_revenue
WHERE ranking = 1
ORDER BY hospital_branch;


 -- ==============================================================================================
-- Treatment Cost vs. cumulitive Average Cost by treatment type
 -- ==============================================================================================
 
 
SELECT
    treatment_id,
    treatment_type,
    treatment_date,
    cost,
    ROUND(
        AVG(cost) OVER (
            PARTITION BY treatment_type
            ORDER BY treatment_date
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ),
        2
    ) AS running_avg_cost
FROM treatments
ORDER BY treatment_type, treatment_date;