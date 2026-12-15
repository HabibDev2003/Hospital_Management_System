package hospital_management;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;

import java.time.LocalDate;
import java.time.LocalDateTime;

import org.junit.jupiter.api.Test;
import org.springframework.web.server.ResponseStatusException;

class DateTimeRulesTest {

    private static final LocalDateTime NOW =
        LocalDateTime.of(2026, 12, 15, 14, 30);

    @Test
    void scheduledAppointmentsMustBeAtOrAfterNow() {
        assertEquals(
            "Scheduled",
            DateTimeRules.validateAppointment(
                LocalDate.of(2026, 12, 15), "15:00", "scheduled", NOW
            )
        );
        assertThrows(
            ResponseStatusException.class,
            () -> DateTimeRules.validateAppointment(
                LocalDate.of(2026, 12, 15), "14:00", "Scheduled", NOW
            )
        );
    }

    @Test
    void completedAppointmentsCannotBeInTheFuture() {
        assertEquals(
            "Completed",
            DateTimeRules.validateAppointment(
                LocalDate.of(2026, 12, 15), "14:00", "Completed", NOW
            )
        );
        assertThrows(
            ResponseStatusException.class,
            () -> DateTimeRules.validateAppointment(
                LocalDate.of(2026, 12, 15), "15:00", "Completed", NOW
            )
        );
    }

    @Test
    void cancelledAppointmentsKeepTheirOriginalTimeAndAcceptLegacyTimeFormat() {
        assertEquals(
            "Cancelled",
            DateTimeRules.validateAppointment(
                LocalDate.of(2026, 12, 15), "09:00 AM", "Cancelled", NOW
            )
        );
        assertEquals(
            "14:30",
            DateTimeRules.formatAppointmentTime("02:30 PM")
        );
    }

    @Test
    void transactionDatesCanBeHistoricalButNotFuture() {
        DateTimeRules.validateNotAfterToday(
            LocalDate.of(2026, 12, 14), "Payment date", NOW.toLocalDate()
        );
        assertThrows(
            ResponseStatusException.class,
            () -> DateTimeRules.validateNotAfterToday(
                LocalDate.of(2026, 12, 16), "Payment date", NOW.toLocalDate()
            )
        );
    }
}
