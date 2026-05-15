CREATE TABLE patient (
  id uuid PRIMARY KEY DEFAULT (gen_random_uuid()),
  identifier varchar(255) UNIQUE NOT NULL,
  name varchar(255) NOT NULL,
  gender varchar(10),
  birth_date date,
  address text,
  "telecom" varchar(255),
  "active" boolean DEFAULT true,
  "created_at" timestamp DEFAULT (now())
);

CREATE TABLE practitioner (
  id uuid PRIMARY KEY DEFAULT (gen_random_uuid()),
  identifier varchar(255) UNIQUE NOT NULL,
  name varchar(255) NOT NULL,
  specialty varchar(255),
  telecom varchar(255),
  active boolean DEFAULT true,
  "created_at" timestamp DEFAULT (now())
);

CREATE TABLE encounter (
  id uuid PRIMARY KEY DEFAULT (gen_random_uuid()),
  patient_id uuid NOT NULL,
  practitioner_id uuid,
  status varchar(50) NOT NULL,
  encounter_date timestamp DEFAULT (now()),
  reason text,
  "created_at" timestamp DEFAULT (now())
);

CREATE TABLE observation (
  id uuid PRIMARY KEY DEFAULT (gen_random_uuid()),
  patient_id uuid NOT NULL,
  encounter_id uuid,
  type varchar(255) NOT NULL,
  value varchar(255) NOT NULL,
  unit varchar(50),
  "recorded_at" timestamp DEFAULT (now())
);

CREATE TABLE medication_request (
  id uuid PRIMARY KEY DEFAULT (gen_random_uuid()),
  patient_id uuid NOT NULL,
  practitioner_id uuid NOT NULL,
  medication_name varchar(255) NOT NULL,
  dosage varchar(255),
  status varchar(50) NOT NULL,
  "created_at" timestamp DEFAULT (now())
);

COMMENT ON COLUMN patient."identifier" IS 'Patient identifier';

COMMENT ON COLUMN patient."name" IS 'Patient full name';

COMMENT ON COLUMN patient."gender" IS 'Male, Female, Other, Unknown';

COMMENT ON COLUMN patient."birth_date" IS 'Patient date of birth';

COMMENT ON COLUMN patient."address" IS 'Full address as a single text field';

COMMENT ON COLUMN patient."telecom" IS 'Contact details, can be phone or email';

COMMENT ON COLUMN patient."active" IS 'Whether the patient is active';

COMMENT ON COLUMN practitioner."identifier" IS 'Practitioner identifier';

COMMENT ON COLUMN practitioner."name" IS 'Practitioner full name';

COMMENT ON COLUMN practitioner."specialty" IS 'Medical specialty, e.g., Cardiology';

COMMENT ON COLUMN practitioner."telecom" IS 'Contact details';

COMMENT ON COLUMN practitioner."active" IS 'Whether the practitioner is active';

COMMENT ON COLUMN encounter."patient_id" IS 'Reference to Patient';

COMMENT ON COLUMN encounter."practitioner_id" IS 'Practitioner responsible';

COMMENT ON COLUMN encounter."status" IS 'planned, in-progress, finished, cancelled';

COMMENT ON COLUMN encounter."encounter_date" IS 'Date and time of encounter';

COMMENT ON COLUMN encounter."reason" IS 'Reason for the visit';

COMMENT ON COLUMN observation."patient_id" IS 'Reference to Patient';

COMMENT ON COLUMN observation."encounter_id" IS 'Reference to Encounter';

COMMENT ON COLUMN observation."type" IS 'Type of observation, e.g., blood pressure';

COMMENT ON COLUMN observation."value" IS 'Value of the observation, e.g., 120/80 mmHg';

COMMENT ON COLUMN observation."unit" IS 'Unit of measurement, e.g., mmHg, bpm';

COMMENT ON COLUMN observation."recorded_at" IS 'Time the observation was recorded';

COMMENT ON COLUMN medication_request."patient_id" IS 'Reference to Patient';

COMMENT ON COLUMN medication_request."practitioner_id" IS 'Prescribing practitioner';

COMMENT ON COLUMN medication_request."medication_name" IS 'Name of prescribed medication';

COMMENT ON COLUMN medication_request."dosage" IS 'Dosage instructions';

COMMENT ON COLUMN medication_request."status" IS 'active, completed, cancelled';

ALTER TABLE encounter ADD FOREIGN KEY (patient_id) REFERENCES patient (id);

ALTER TABLE encounter ADD FOREIGN KEY (practitioner_id) REFERENCES practitioner (id);

ALTER TABLE observation ADD FOREIGN KEY (patient_id) REFERENCES patient (id);

ALTER TABLE observation ADD FOREIGN KEY (encounter_id) REFERENCES encounter (id);

ALTER TABLE medication_request ADD FOREIGN KEY (patient_id) REFERENCES patient (id);

ALTER TABLE medication_request ADD FOREIGN KEY (practitioner_id) REFERENCES practitioner (id);
