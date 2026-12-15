package hospital_management;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

import jakarta.servlet.http.HttpSession;

import org.junit.jupiter.api.Test;
import org.springframework.mock.web.MockHttpServletRequest;
import org.springframework.mock.web.MockHttpServletResponse;

class ApiRoleInterceptorTest {

    private final ApiRoleInterceptor interceptor = new ApiRoleInterceptor();

    @Test
    void deniesUnauthenticatedApiRequests() throws Exception {
        MockHttpServletRequest request = request("/api/patients", "GET");
        MockHttpServletResponse response = new MockHttpServletResponse();

        assertFalse(interceptor.preHandle(request, response, new Object()));
        assertEquals(401, response.getStatus());
    }

    @Test
    void limitsDoctorToClinicalResourcesAndLinkedRecord() throws Exception {
        assertTrue(authorize("/api/appointments", "GET", "Doctor", 2001));
        assertTrue(authorize("/api/patients", "GET", "Doctor", 2001));
        assertTrue(authorize("/api/prescriptions", "POST", "Doctor", 2001));
        assertTrue(authorize("/api/medicines", "GET", "Doctor", 2001));
        assertFalse(authorize("/api/payments", "GET", "Doctor", 2001));
        assertFalse(authorize("/api/expenses", "GET", "Doctor", 2001));
        assertFalse(authorize("/api/users", "GET", "Doctor", 2001));
        assertFalse(authorize("/api/departments", "GET", "Doctor", 2001));
        assertFalse(authorize("/api/appointments/1", "DELETE", "Doctor", 2001));
        assertFalse(authorize("/api/appointments/1", "PUT", "Doctor", null));
    }

    @Test
    void limitsReceptionistToFrontDeskResources() throws Exception {
        assertTrue(authorize("/api/payments", "POST", "Receptionist", null));
        assertTrue(authorize("/api/doctors", "GET", "Receptionist", null));
        assertTrue(authorize("/api/departments", "GET", "Receptionist", null));
        assertTrue(authorize("/api/patients", "POST", "Receptionist", null));
        assertTrue(authorize("/api/appointments", "PUT", "Receptionist", null));
        assertFalse(authorize("/api/doctors/1", "PUT", "Receptionist", null));
        assertFalse(authorize("/api/prescriptions", "GET", "Receptionist", null));
        assertFalse(authorize("/api/medicines", "GET", "Receptionist", null));
        assertFalse(authorize("/api/expenses", "GET", "Receptionist", null));
        assertFalse(authorize("/api/users", "GET", "Receptionist", null));
    }

    @Test
    void allowsAdminApiOperations() throws Exception {
        assertTrue(authorize("/api/users", "DELETE", "Admin", null));
        assertTrue(authorize("/api/expenses", "GET", "Admin", null));
    }

    private boolean authorize(
            String path, String method, String role, Integer doctorId)
            throws Exception {
        MockHttpServletRequest request = request(path, method);
        HttpSession session = request.getSession(true);
        session.setAttribute("userId", 1);
        session.setAttribute("role", role);
        session.setAttribute("doctorId", doctorId);
        MockHttpServletResponse response = new MockHttpServletResponse();

        boolean allowed = interceptor.preHandle(request, response, new Object());
        if (!allowed) {
            assertEquals(403, response.getStatus());
        }
        return allowed;
    }

    private MockHttpServletRequest request(String path, String method) {
        MockHttpServletRequest request = new MockHttpServletRequest();
        request.setRequestURI(path);
        request.setMethod(method);
        return request;
    }
}
