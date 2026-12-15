-- Run once on databases created before role-based access was added.
ALTER TABLE Users ADD (Doctor_ID NUMBER);

ALTER TABLE Users ADD CONSTRAINT uq_user_doctor UNIQUE (Doctor_ID);

ALTER TABLE Users ADD CONSTRAINT fk_user_doctor
    FOREIGN KEY (Doctor_ID) REFERENCES Doctor(Doctor_ID);

UPDATE Users
SET Doctor_ID = 2001
WHERE User_ID = 3003
  AND Username = 'doctor01'
  AND Role = 'Doctor';

ALTER TABLE Users ADD CONSTRAINT chk_user_doctor_role
    CHECK ((Role = 'Doctor' AND Doctor_ID IS NOT NULL)
        OR (Role <> 'Doctor' AND Doctor_ID IS NULL));

COMMIT;
