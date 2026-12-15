
package hospital_management;

import java.util.List;

import jakarta.servlet.http.HttpSession;

import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

@RestController
@RequestMapping("/api/prescription-medicines")
@CrossOrigin
public class PrescriptionMedicineController {

    private final JdbcTemplate jdbc;

    public PrescriptionMedicineController(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    // GET all prescription-medicine records
    @GetMapping
    public List<PrescriptionMedicine> getAll(HttpSession session) {
        if (isDoctor(session)) {
            return jdbc.query(
                "SELECT pm.Prescription_ID, pm.Medicine_ID, pm.Quantity, pm.Instructions " +
                "FROM Prescription_Medicine pm JOIN Prescription p " +
                "ON p.Prescription_ID = pm.Prescription_ID " +
                "WHERE p.Doctor_ID = ? ORDER BY pm.Prescription_ID, pm.Medicine_ID",
                this::mapRecord,
                doctorId(session)
            );
        }
        return jdbc.query(
            "SELECT Prescription_ID, Medicine_ID, Quantity, Instructions " +
            "FROM Prescription_Medicine " +
            "ORDER BY Prescription_ID, Medicine_ID",
            this::mapRecord
        );
    }

    // GET by composite ID
    @GetMapping("/{prescriptionId}/{medicineId}")
    public PrescriptionMedicine getById(
        @PathVariable int prescriptionId,
        @PathVariable int medicineId,
        HttpSession session
    ) {
        if (isDoctor(session)) {
            requireOwnPrescription(prescriptionId, doctorId(session));
        }
        List<PrescriptionMedicine> records = jdbc.query(
            "SELECT Prescription_ID, Medicine_ID, Quantity, Instructions " +
            "FROM Prescription_Medicine " +
            "WHERE Prescription_ID = ? AND Medicine_ID = ?",
            this::mapRecord,
            prescriptionId,
            medicineId
        );

        if (records.isEmpty()) {
            throw new ResponseStatusException(
                HttpStatus.NOT_FOUND, "Record not found"
            );
        }

        return records.get(0);
    }

    // POST new prescription-medicine record
    @PostMapping
    public String add(
            @RequestBody PrescriptionMedicineRequest record,
            HttpSession session) {
        if (isDoctor(session)) {
            requireOwnPrescription(record.prescriptionId(), doctorId(session));
        }
        jdbc.update(
            "INSERT INTO Prescription_Medicine " +
            "(Prescription_ID, Medicine_ID, Quantity, Instructions) " +
            "VALUES (?, ?, ?, ?)",
            record.prescriptionId(),
            record.medicineId(),
            record.quantity(),
            record.instructions()
        );

        return "Prescription medicine added successfully";
    }

    // PUT update prescription-medicine record
    @PutMapping("/{prescriptionId}/{medicineId}")
    public String update(
        @PathVariable int prescriptionId,
        @PathVariable int medicineId,
        @RequestBody PrescriptionMedicineRequest record,
        HttpSession session
    ) {
        if (isDoctor(session)) {
            int doctorId = doctorId(session);
            requireOwnPrescription(prescriptionId, doctorId);
            requireOwnPrescription(record.prescriptionId(), doctorId);
        }
        int rows = jdbc.update(
            "UPDATE Prescription_Medicine " +
            "SET Prescription_ID = ?, Medicine_ID = ?, " +
            "Quantity = ?, Instructions = ? " +
            "WHERE Prescription_ID = ? AND Medicine_ID = ?",
            record.prescriptionId(),
            record.medicineId(),
            record.quantity(),
            record.instructions(),
            prescriptionId,
            medicineId
        );

        if (rows == 0) {
            throw new ResponseStatusException(
                HttpStatus.NOT_FOUND, "Record not found"
            );
        }

        return "Prescription medicine updated successfully";
    }

    // DELETE by composite key
    @DeleteMapping("/{prescriptionId}/{medicineId}")
    public String delete(
        @PathVariable int prescriptionId,
        @PathVariable int medicineId,
        HttpSession session
    ) {
        if (isDoctor(session)) {
            requireOwnPrescription(prescriptionId, doctorId(session));
        }
        int rows = jdbc.update(
            "DELETE FROM Prescription_Medicine " +
            "WHERE Prescription_ID = ? AND Medicine_ID = ?",
            prescriptionId,
            medicineId
        );

        if (rows == 0) {
            throw new ResponseStatusException(
                HttpStatus.NOT_FOUND, "Record not found"
            );
        }

        return "Prescription medicine deleted successfully";
    }

    private PrescriptionMedicine mapRecord(
            java.sql.ResultSet rs, int rowNum) throws java.sql.SQLException {
        return new PrescriptionMedicine(
            rs.getInt("PRESCRIPTION_ID"),
            rs.getInt("MEDICINE_ID"),
            rs.getInt("QUANTITY"),
            rs.getString("INSTRUCTIONS")
        );
    }

    private boolean isDoctor(HttpSession session) {
        return "Doctor".equals(session.getAttribute("role"));
    }

    private int doctorId(HttpSession session) {
        Object value = session.getAttribute("doctorId");
        if (value instanceof Number number) {
            return number.intValue();
        }
        throw new ResponseStatusException(
            HttpStatus.FORBIDDEN, "Doctor account has no linked doctor record."
        );
    }

    private void requireOwnPrescription(int prescriptionId, int doctorId) {
        Integer count = jdbc.queryForObject(
            "SELECT COUNT(*) FROM Prescription WHERE Prescription_ID = ? AND Doctor_ID = ?",
            Integer.class,
            prescriptionId,
            doctorId
        );
        if (count == null || count == 0) {
            throw new ResponseStatusException(
                HttpStatus.NOT_FOUND, "Prescription not found"
            );
        }
    }

    public record PrescriptionMedicine(
        int prescriptionId,
        int medicineId,
        int quantity,
        String instructions
    ) {}

    public record PrescriptionMedicineRequest(
        Integer prescriptionId,
        Integer medicineId,
        Integer quantity,
        String instructions
    ) {}
}
