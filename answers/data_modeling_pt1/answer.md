### Thoughts

> Create a model that allows people to track Tasks over time.

Key information

- Three People
- 3 Tasks
  - Task daily
  - Task weekly
  - Task monthly
- enums
  - task_occurence_status
    - not_started
    - in_progress
    - completed
  - task_occurence
    - daily
    - weekly
    - monthly

team_member

- id::int
- created_at::timestamp
- employee_started_at::timestamp
- employee_ended_at::timestamp
- first_name::varchar(50)
- last_name::varchat(50)
- updated_at::timestamp

task

- id::int
- created_at::timestamp
- name::varchar(50)
- cadence::enum
- starts_at::timestamp
- ends_at::timestamp
- max_occurrences::int

task_occurence

- id::int
- created_at::timestamp
- task_id::int ref tasks
- status::enum
- occurence_number::int
- assigned_team_member_id::int ref team_members
- updated_at::timestamp
- completed_at::timestamp
- in_progress_at::timestamp

Argument that occurence can be a calculated field from task_occurrences to tasks mapped but really a definition of whether or not you want compute to be an easy derivision on a column or aggregate query or really within the programming language itself

### Business Queries

Measurement of tasks and grabbing tasks

1. Query all tasks

`select * from task`

2. Query all team_members

`select * from team_member`

3. Query all task occurrences

`select * from task_occurence`

4. Query all tasks that have been completed

```sql
select
    task_occurence.id,
    task.name
    task_occurence.created_at,
    task_occurence.completed_at,
    team_members.first_name || ' ' || team_members.last_name as completed_by_team_member_name
from
    task_occurence
    left join team_member on
        team_member.id = task_occurrences.assigned_team_member_id
    left join task on
        tasks.id = task_occurence.id
where
    completed_at is not null
```

5. Query which tasks still need to be done

```sql
with task_occurrences as (

    select
        task_id,
        count(*) as num_completed_times
    from task_occurence
    where
        completed_at is not null
    group by
        1

)

task_max_occurrences as (

    select
        id,
        max_occurrences,
    from
        task

)

select
    *
from
    task_max_occurrences
    left join tax_occurrences
        on tax_occurrences.task_id = task_max_occurrences.id
where
    task_occurences.num_completed_times < task_occurences.max_occurences
```
