**Beginner Level (1-3)**

> 1. **Retrieve all active patients**

Write a query to return all patients who are active.

```sql
select
	*
from
	patient
where
	active
```

2. **Find encounters for a specific patient**

Given a patient_id, retrieve all encounters for that patient, including the status and encounter date.

```sql
select
	patient_id,
	status,
	encounter_date,
	reason,
from
	encounter
where
	patient_id = $1
```

3. **List all observations recorded for a patient**

Write a query to fetch all observations for a given patient_id, showing the observation type, value, unit, and recorded date.

```sql

select
	patient_id,
	type,
	value,
	unit,
	date_trunc('day',recorded_at) as recorded_date
from
	observation
where
	patient_id = $1
limit 1

```

**Intermediate Level (4-7)**

4. **Find the most recent encounter for each patient**

Retrieve each patient’s most recent encounter (based on encounter_date). Return the patient_id, encounter_date, and status.

```sql
-- Retrieve each patient’s most recent encounter (based on encounter_date). Return the patient_id, encounter_date, and status.

with encounter_rn as (

	select
		id,
		patient_id,
		row_number() over(partition by patient_id order by encounter_date desc) as rn
	from
		encounter

)

select
	encounter.patient_id,
	encounter.status,
	encounter.encounter_date
from
	encounter
	join encounter_rn
		on encounter.id = encounter_rn.id
		and encounter_rn.rn = 1

```

5. **Find patients who have had encounters with more than one practitioner**

Write a query to return a list of patient IDs who have had encounters with more than one distinct practitioner.

```sql

with patients_more_than_one_practitioner as (

	select
		patient_id,
		count(distinct practitioner_id) as num_practitioners
	from
		encounter
	group by
		1
	having
		count(distinct practitioner_id) > 1

)

select
	string_agg(patient_id::text,', ') as patient_string_list
from
	patients_more_than_one_practitioner

```

6. **Find the top 3 most prescribed medications**

Write a query to find the three most commonly prescribed medications from the MedicationRequest table, sorted by the number of prescriptions.

```sql

select
	medication_name,
	count(*) as num_prescriptions
from
	medication_request
where
	status != 'cancelled'
group by
	1
order by
	2 desc
limit 3

```

7. **Get practitioners who have never prescribed any medication**

Write a query to find all practitioners who do not appear in the MedicationRequest table as a prescribing practitioner.

```sql
with distinct_prescribing_practitioner_ids as (

	select
		distinct practitioner_id
	from
		medication_request
	where
		status != 'cancelled'

)

select
	*
from
	practitioner
where
	not exists (select practitioner_id from distinct_prescribing_practitioner_ids where distinct_prescribing_practitioner_ids.practitioner_id = practitioner.id)
```

**Advanced Level (8-10)**

8. **Find the average number of encounters per patient**

Calculate the average number of encounters per patient, rounded to two decimal places.

```sql

with patient_visit_counts as (

	select
		patient_id,
		count(*) as num_encounters
	from
		encounter
	where
		status != 'cancelled'
	group by
		1

)

select
	round(avg(num_encounters),2) as avg_encounters
from
	patient_visit_counts
```

9. **Identify patients who have never had an encounter but have a medication request**

Write a query to find patients who have a record in the MedicationRequest table but no associated encounters in the Encounter table.

```sql

with patients_with_medication_request_record as (

	select
		distinct patient_id
	from
		medication_request


),

patients_with_encounter as (

	select
		distinct patient_id
	from
		encounter

)

select
	*
from
	patients_with_medication_request_record
where
	not exists (select * from patients_with_encounter where patient_id = patients_with_medication_request_record.patient_id)

```

10. **Determine patient retention by cohort**

Write a query to count how many patients had their first encounter in each month (YYYY-MM format) and still had at least one encounter in the following six months.

```sql
with encounters as (

	select
		*
	from
		encounter

),

first_encounter as (

	select
		patient_id,
		min(encounter_date) as first_encounter_date
	from
		encounters
	group by
		1

),

patients_with_encounters_with_followup as (

	select
		first_encounter.*
	from
		first_encounter
		join encounter
			on first_encounter.patient_id = encounter.patient_id
			and encounter.encounter_date
				between first_encounter.first_encounter_date and first_encounter_date + interval '6 month'

)

select
	to_char(first_encounter_date,'yyyy-mm') as encounter_month,
	count(*) as num_patients_with_followup
from
	patients_with_encounters_with_followup
group by
	1
```
