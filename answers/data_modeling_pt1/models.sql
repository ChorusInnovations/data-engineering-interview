create type task_cadence as enum ('daily','weekly','monthly');

create type task_occurrence_status as enum ('not_started','in_progress','completed');

create table team_member (
    id serial primary key,
    created_at timestamp not null default now(),
    updated_at timestamp not null default now(),
    employee_started_at timestamp not null,
    employee_ended_at timestamp,
    first_name varchar(50) not null,
    last_name varchar(50) not null
);

create table task (
    id serial primary key,
    created_at timestamp not null default now(),
    name varchar(50) not null,
    cadence task_cadence not null,
    starts_at timestamp not null,
    ends_at timestamp,
    max_occurrences int not null check (max_occurrences > 0)
);

create table task_occurrence (
    id serial primary key,
    created_at timestamp not null default now(),
    updated_at timestamp not null default now(),
    task_id int not null references task(id),
    status task_occurrence_status not null default 'not_started',
    occurrence_number int not null check (occurrence_number > 0),
    assigned_team_member_id int references team_member(id),
    in_progress_at timestamp,
    completed_at timestamp,
    unique (task_id, occurrence_number)
);