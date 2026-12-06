select*from loan_details;
select*from emi_information;



-- 1) Write a query to find all loans where the loan amount is between ₹200,000 and ₹500,000, 
-- interest rate is greater than 12%, customer age is between 30 and 45 years, 
-- and the loan status is either 'Active' or 'Partially Paid', and the disbursement date is in the year 2022 or 2023. 
select *from loan_details
where loan_amount between 200000 and 500000
and interest_rate > 12
and customer_age between 30 and 45
and loan_status IN ("Active", "Partially Paid")
and YEAR(disbursement_date) IN (2022, 2023);


-- 2) Retrieve loan records where the customer's credit score is below 650, 
-- annual income is less than ₹500,000, existing loans count is more than 2, default history is 1, 
-- and the loan purpose is either 'Personal' or 'Debt Consolidation', and the processing fee percentage is above 2%. 
select * from loan_details
where credit_score < 650
and annual_income < 500000
and existing_loans_count > 2
and default_history = 1
and loan_purpose IN ("Personal", "Debt Consolidation")
and processing_fee_percent > 2;
  
  
-- 3) Find all EMI records where the late fee is greater than ₹100, the EMI status is 'Overdue', payment method is either 'Cheque' or 'Cash', 
-- the EMI due date is in the first quarter of 2023 (Jan-Mar), and the total amount paid is less than the EMI amount. 
select e.*,l.emi_amount
from emi_information e
join loan_details l ON e.loan_id = l.loan_id
where e.late_fee > 100
and e.emi_status = "Overdue"
and e.payment_method IN ("Cheque", "Cash")
and e.emi_due_date between "2023-01-01" AND "2023-03-31"
and e.total_amount_paid < l.emi_amount;
  
  
-- 4) List all loans where the collateral type is 'Property' or 'Gold', collateral value is at least 1.5 times the loan amount, 
-- the customer has insurance (has_insurance = 1), 
-- the bank name is either 'SBI' or 'HDFC', and the loan tenure is more than 60 months but less than 240 months.   
select * from loan_details
where collateral_type IN ("Property", "Gold")
and collateral_value >= loan_amount * 1.5
and has_insurance = 1
and bank_name IN ("SBI", "HDFC")
and loan_tenure_months > 60
and loan_tenure_months < 240; 
  
  
-- 5)Retrieve EMI records where the bounce reason is not NULL, penalty charged is greater than ₹500, the EMI number is between 5 and 15, 
-- the outstanding principal after EMI is less than ₹100,000, and the payment method was 'Autodebit' but it bounced.
select * from emi_information
where bounce_reason is not null
and penalty_charged > 500
and emi_number between 5 AND 15
and outstanding_principal_after_emi < 100000
and payment_method = "Autodebit"
and is_emi_bounced = 1;
  
  
-- 6)Find loans where the customer lives in a state that starts with 'M' or 'N', the city name contains 'pur' or 'abad', the pincode starts with '3' or '4', 
-- the country is 'India', and the employment type is either 'Salaried' or 'Professional' with annual income above ₹800,000.   
select * from loan_details
where (state like "M%" or state like "N%")
and (city like "%pur%" or city like "%abad%")
and (pincode like "3%" or pincode like "4%")
and country = "India"
and employment_type in ("Salaried", "Professional")
and annual_income > 800000;
  
  
-- 7)List all loans where the processing fee amount is greater than ₹5,000, 
-- GST on processing fee is more than ₹900, the EMI bounce count is 0, the is_npa flag is 0, 
-- and the loan was either approved within 10 days of application or disbursed within 5 days of approval. 
select *
from loan_details
where processing_fee_amount > 5000
and gst_on_processing_fee > 900
and emi_bounce_count = 0
and is_npa = 0
and (datediff(approval_date, application_date) <= 10 or
datediff(disbursement_date, approval_date) <= 5
      );


-- 8) Retrieve EMI records where the transaction ID contains '5' and '8', the bank reference number starts with 'REF1', the payment date is after the due 
-- date by more than 7 days, the late fee is between ₹200 and ₹400, and the total amount paid includes the late fee
select *
from emi_information
where transaction_id like "%5%"
and transaction_id like "%8%"
and bank_reference_number like "REF1%"
and datediff(emi_paid_date, emi_due_date) > 7
and late_fee between 200 and 400
and total_amount_paid >= late_fee;
      
      
      
 -- 9)List all EMI records where the principal component is greater than the interest component, 
--  the EMI number is odd, the EMI status is 'Paid', the created_at timestamp is from the year 2024, 
--  and the outstanding principal after EMI is more than 50% of the original loan amount.      
select e.*
from emi_information e
join loan_details l
on e.loan_id = l.loan_id
where e.principal_amount > e.interest_amount
and mod(e.emi_number, 2) = 1
and e.emi_status = "Paid"
and year(e.created_at) = 2024
and e.outstanding_principal_after_emi > l.loan_amount * 0.5;
  
  
-- 10)For each loan status category, find the count of loans, average loan amount, average interest rate, and total existing loan amount,
--  but only include status categories where the average credit score is above 700 and the count of loans is more than 500.  
select loan_status,count(loan_id) as total_loans,avg(loan_amount) as average_loan_amount,avg(interest_rate) as average_interest_rate,
sum(total_existing_loan_amount) as total_existing_loan_amount
from loan_details
group by loan_status
having avg(credit_score) > 700
and count(loan_id) > 500;
   
   
-- 11)Group loans by bank name and employment type combination, calculate total loan amount disbursed, 
-- average processing fee percentage, and count of customers with default history, 
-- only showing groups where the total loan amount exceeds ₹50,000,000 and average interest rate is less than 12%.  
select
bank_name,
employment_type,
sum(loan_amount) as total_loan_amount,
avg(processing_fee_percent) as average_processing_fee,
sum(default_history) as customers_with_default
from loan_details
group by bank_name, employment_type
having sum(loan_amount) > 50000000
and avg(interest_rate) < 12;  
   
   
-- 12)Group EMI records by emi_status and payment_method, showing total amount paid, 
-- average late fee, count of bounced EMIs, and sum of penalty charged, 
-- only including groups where the total amount paid is greater than ₹10,000,000 and the average late fee is less than ₹150. 
select
emi_status,
payment_method,
sum(total_amount_paid) as total_amount_paid,
avg(late_fee) as average_late_fee,
sum(is_emi_bounced) as bounced_emi_count,
sum(penalty_charged) as total_penalty_charged
from emi_information
group by emi_status, payment_method
having sum(total_amount_paid) > 10000000
and avg(late_fee) < 150;
   
   
 -- 13)For each city and loan status combination, calculate the average loan amount, total annual income sum, average customer age, 
--  and count of defaulted loans, only showing groups where the average loan amount is above ₹250,000 and the count of loans is at least 50. 
select city,loan_status,
avg(loan_amount)as avg_loan_amount,sum(annual_income) as sum_annual_income,
avg(customer_age)as customer_age,count(default_history) as count_default_history from loan_details
group by city,loan_status
having avg(loan_amount) >250000 and count(*) <=50;
   
   
 -- 14)Write a query to list all active loans sorted first by credit score in descending order, then by loan amount in descending order, 
--  then by annual income ascending, and finally by customer age ascending, but only show the top 200 records.   
select * from loan_details
where loan_status = "Active"
order by
credit_score desc,
loan_amount desc,
annual_income asc,
customer_age asc
limit 200;


-- 15)Retrieve all paid EMI records sorted by late fee descending, then by total amount paid descending, 
-- then by EMI due date ascending, then by transaction ID descending, and finally by created_at timestamp ascending
select * from emi_information
where emi_status = "Paid"
order by
late_fee desc,
total_amount_paid desc,
emi_due_date asc,
transaction_id desc,
created_at asc;
    
    
  -- 16)List all defaulted loans sorted by total existing loan amount descending, then by default history descending,
--   then by emi_bounce_count descending, then by processing fee amount ascending, and finally by loan tenure months descending.  
select * from loan_details
where loan_status = "Defaulted"
order by
total_existing_loan_amount desc,
default_history desc,
emi_bounce_count desc,
processing_fee_amount asc,
loan_tenure_months desc;
    
    
--   17)Find all customers who have taken multiple loans, sorted first by existing loans count descending, 
--   then by total existing loan amount descending, then by annual income descending, then by customer age ascending, and finally by credit score ascending.
select customer_id, customer_name, existing_loans_count, 
total_existing_loan_amount, 
annual_income, customer_age, credit_score
from loan_details
where customer_id in (
 select customer_id
    from loan_details
    group by customer_id
    having count(*) > 1
)
order by existing_loans_count desc,
         total_existing_loan_amount desc,
         annual_income desc,
         customer_age asc,
         credit_score asc;
         
         
-- 18)Retrieve EMI records for loans with collateral, sorted by collateral value descending, then by loan amount descending, then by EMI number ascending, 
-- then by outstanding principal after EMI descending, and finally by penalty charged descending.
 select e.*,
    l.collateral_value,
    l.loan_amount
from emi_information e
join loan_details l
    on e.loan_id = l.loan_id
where l.collateral_required = 1
order by
l.collateral_value desc,
l.loan_amount desc,
e.emi_number asc,
e.outstanding_principal_after_emi desc,
e.penalty_charged desc;         


-- 19) Write a query to show for each loan ID: the original loan amount, total EMI amount paid (sum of total_amount_paid),
--  remaining principal (original loan amount minus sum of principal_amount),
--  payment e iciency (total_amount_paid / original loan amount * 100),and a status flag using CASE WHEN remaining principal <= 0 THEN 'Fully Paid' WHEN remaining principal < original loan amount * 0.5 THEN 'Partially Paid' ELSE 'Underpaid' END
select l.loan_id,
       l.loan_amount as original_loan_amount,
       sum(e.total_amount_paid) as total_emi_paid,
       l.loan_amount - sum(e.principal_amount) as remaining_principal,
       round(sum(e.total_amount_paid) / l.loan_amount * 100, 2) as payment_efficiency,
       case
           when l.loan_amount - sum(e.principal_amount) <= 0
			then "Fully Paid"
           when l.loan_amount - sum(e.principal_amount) < l.loan_amount * 0.5
			then "Partially Paid"
           else "Underpaid"
       end as status_flag
from loan_details l
join emi_information e
    on l.loan_id = e.loan_id
where e.emi_status = "Paid"
group by l.loan_id, l.loan_amount;


-- 20) For each customer, display: customer_id, customer_name, UPPER(city) as city_upper, LENGTH(phone_number) as phone_digits, CONCAT(SUBSTRING(loan_id, 3, 4), '-', 
-- SUBSTRING(customer_id, 5, 4)) as custom_ref, and calculate the number of years between disbursement_date and today using DATEDIFF. 
select
    customer_id,
    customer_name,
    upper(city) as city_upper,
    length(customer_phone) as phone_digits,
    concat(
        substring(loan_id, 3, 4),
        "-",
        substring(customer_id, 5, 4)
    ) as custom_ref,
    datediff(curdate(), disbursement_date) / 365
        as years_since_disbursement
from loan_details;


-- 21)Create a query that shows loan performance metrics: loan_id, loan_amount, interest_rate, number of EMIs paid 
-- (using COUNT of emi_id), number of EMIs bounced (SUM of is_emi_bounced), bounce rate (SUM(is_emi_bounced) * 100.0 / COUNT(emi_id)), 
-- and a risk category using CASE WHEN bounce_rate > 20 THEN 'High Risk' WHEN bounce_rate > 10 THEN 'Medium Risk' ELSE 'Low Risk' END. 
select loan_id,loan_amount,interest_rate,emi_count,
bounced_emis,bounce_rate,
    case
	when bounce_rate > 20 then "High Risk"
	when bounce_rate > 10 then "Medium Risk"
	else "Low Risk"
    end as risk_category
from (
    select
	l.loan_id,l.loan_amount,
	l.interest_rate,
	count(e.emi_id) as emi_count,
	coalesce(sum(e.is_emi_bounced), 0) as bounced_emis,
	coalesce(sum(e.is_emi_bounced), 0)
            * 100.0 / nullif(count(e.emi_id), 0) as bounce_rate
    from loan_details l
    left join emi_information e
        on l.loan_id = e.loan_id
    group by l.loan_id, l.loan_amount, l.interest_rate
) as x;


-- 22)Write a query to analyze customer segmentation: extract domain from email using SUBSTRING_INDEX, 
-- categorize age groups (CASE WHEN age < 30 THEN 'Young' WHEN age BETWEEN 30 AND 50 THEN 'Middle' ELSE 'Senior' END),
-- calculate months since last EMI payment using DATEDIFF with MAX(emi_paid_date), and determine if the customer is active based on last payment being within 90 days. 
select l.loan_id,l.customer_id,l.customer_name,
    substring_index(l.customer_email, "@", -1) as email_domain,
    case
	when l.customer_age < 30 then "Young"
	when l.customer_age between 30 and 50 then "Middle"
	else "Senior"
    end as age_group,
    datediff(curdate(), max(e.emi_paid_date)) / 30
        as months_since_last_payment,
    case
	when max(e.emi_paid_date) >= curdate() - interval 90 day
	then "Active"
	else "Inactive"
    end as customer_status
from loan_details l
left join emi_information e
    on l.loan_id = e.loan_id
group by
l.loan_id,
l.customer_id,
l.customer_name,
l.customer_email,
l.customer_age;
    
    
-- 23)Calculate financial ratios and metrics: loan_amount to annual_income ratio (loan_amount/annual_income) as debt_to_income, 
-- EMI to monthly income ratio (emi_amount/(annual_income/12)) as emi_burden, total paid to total penalty ratio (SUM(total_amount_paid)/NULLIF(SUM(penalty_charged),0)), 
-- and classify loan a	ordability using CASE WHEN emi_burden < 0.3 THEN 'A ordable' WHEN emi_burden < 0.5 THEN 'Stretched' ELSE 'Overburdened' END. 
with loan_metrics as (
select l.loan_id, l.loan_amount, l.annual_income, l.emi_amount,
l.loan_amount / nullif(l.annual_income, 0)
	as debt_to_income,
l.emi_amount / nullif(l.annual_income / 12, 0)
	as emi_burden,
        coalesce(sum(e.total_amount_paid), 0)
            / nullif(sum(e.penalty_charged), 0)
            as total_paid_to_penalty_ratio
from loan_details l
left join emi_information e
on l.loan_id = e.loan_id
group by
l.loan_id,
l.loan_amount,
l.annual_income,
l.emi_amount
)
select loan_id, loan_amount, debt_to_income, emi_burden, total_paid_to_penalty_ratio,
    case
	when emi_burden < 0.3 then "Affordable"
    when emi_burden < 0.5 then "Stretched"
else "Overburdened"
    end as loan_affordability
from loan_metrics;



--  24)Write a query to find text patterns: customer names that have 'a' as the second character,
--  states that end with 'a' or 'e', cities that contain 'nagar' or 'gram',
--  email addresses that have numbers in them, and phone numbers that have repeating digits (using LIKE with pattern matching).    
select
    t.loan_id,
    t.emi_number,
    t.emi_due_date,
    t.emi_paid_date,
    t.days_delayed,
    t.running_principal_paid,

    case
        when t.days_delayed <= 0 then "On Time"
        when t.days_delayed <= 7 then "Slightly Late"
        else "Very Late"
    end as payment_flag

from (
    select
        l.loan_id,
        e.emi_number,
        e.emi_due_date,
        e.emi_paid_date,

        datediff(e.emi_paid_date, e.emi_due_date) as days_delayed,

        sum(e.principal_amount) over (
            partition by l.loan_id
            order by e.emi_number
            rows between unbounded preceding and current row
        ) as running_principal_paid

    from loan_details l
    inner join emi_information e
        on l.loan_id = e.loan_id

    where e.emi_status = "Paid"
) t

order by
    t.loan_id,
    t.emi_number;
    
    
 -- 25)Write a query to identify loans where the total amount paid in EMIs (SUM(total_amount_paid)) is less than the processing fee amount plus GST, 
--  join the tables appropriately, include loans where the customer lives in a metropolitan city (city IN ('Mumbai', 'Delhi', 'Bangalore', 'Chennai', 'Kolkata')), 
--  the employment type is 'SelfEmployed', and the number of EMIs paid is less than 6. 
 select l.loan_id, l.customer_name, l.city,
	l.processing_fee_amount + l.gst_on_processing_fee as fee_with_gst,
       coalesce(sum(e.total_amount_paid), 0) as total_paid,
       count(e.emi_id) as emis_paid
from loan_details l
left join emi_information e
       on l.loan_id = e.loan_id
      and e.emi_status = "Paid"
where l.city in ("Mumbai", "Delhi", "Bangalore", "Chennai", "Kolkata")
  and l.employment_type = "SelfEmployed"
group by l.loan_id, l.customer_name, l.city,
         l.processing_fee_amount, l.gst_on_processing_fee
having coalesce(sum(e.total_amount_paid), 0) < l.processing_fee_amount + l.gst_on_processing_fee
   and count(e.emi_id) < 6;