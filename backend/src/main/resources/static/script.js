"use strict";

const themeStorageKey = "novax_theme";
const hospitalLogoStorageKey = "novax_hospital_logo";
let pendingHospitalLogo = localStorage.getItem(hospitalLogoStorageKey);

function applyHospitalLogo(savedLogo = localStorage.getItem(hospitalLogoStorageKey)) {
    document.querySelectorAll("[data-logo-upload]").forEach(button => {
        button.replaceChildren();
        if (!savedLogo) {
            button.innerHTML = '<svg viewBox="0 0 24 24" aria-hidden="true" focusable="false"><path d="M3 21V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2v16"/><path d="M7 21v-5h10v5M9 7h6M12 4v6"/><rect x="7.5" y="11" width="9" height="5" rx="1"/></svg>';
            return;
        }
        const image = document.createElement("img");
        image.src = savedLogo;
        image.alt = "Hospital logo";
        button.appendChild(image);
    });
}

applyHospitalLogo();

document.querySelectorAll("[data-logo-upload]").forEach(button => {
    button.addEventListener("click", () => {
        document.getElementById("hospitalLogoInput").click();
    });
});

document.getElementById("hospitalLogoInput").addEventListener("change", event => {
    const file = event.target.files[0];
    if (!file) return;

    if (!["image/png", "image/jpeg", "image/webp"].includes(file.type)) {
        alert("Please choose a JPG, PNG or WEBP image.");
        event.target.value = "";
        return;
    }

    if (file.size > 5 * 1024 * 1024) {
        alert("The logo image must be smaller than 5 MB.");
        event.target.value = "";
        return;
    }

    const reader = new FileReader();
    reader.onload = () => {
        const sourceImage = new Image();
        sourceImage.onload = () => {
            const canvas = document.createElement("canvas");
            const size = 256;
            canvas.width = size;
            canvas.height = size;

            const context = canvas.getContext("2d");
            const scale = Math.max(size / sourceImage.width, size / sourceImage.height);
            const width = sourceImage.width * scale;
            const height = sourceImage.height * scale;
            context.drawImage(sourceImage, (size - width) / 2, (size - height) / 2, width, height);

            const logo = canvas.toDataURL("image/jpeg", 0.88);
            const app = document.getElementById("mainApp");
            if (app && !app.classList.contains("app-locked")) {
                pendingHospitalLogo = logo;
                updateSettingsStatus();
            } else {
                localStorage.setItem(hospitalLogoStorageKey, logo);
                pendingHospitalLogo = logo;
                applyHospitalLogo(logo);
            }
        };
        sourceImage.onerror = () => alert("The selected image could not be opened.");
        sourceImage.src = reader.result;
    };
    reader.onerror = () => alert("Could not read the selected image.");
    reader.readAsDataURL(file);
});

function setTheme(theme) {
    const activeTheme = theme === "light" ? "light" : "dark";
    document.documentElement.dataset.theme = activeTheme;
    localStorage.setItem(themeStorageKey, activeTheme);

    document.querySelectorAll("[data-theme-toggle]").forEach(button => {
        const nextTheme = activeTheme === "dark" ? "light" : "dark";
        button.textContent = nextTheme === "light"
            ? "☀ Light mode"
            : "☾ Dark mode";
        button.setAttribute("aria-label", "Switch to " + nextTheme + " mode");
        button.title = "Switch to " + nextTheme + " mode";
    });
}

setTheme(localStorage.getItem(themeStorageKey) || "dark");
document.querySelectorAll("[data-theme-toggle]").forEach(button => {
    button.addEventListener("click", () => {
        const nextTheme =
            document.documentElement.dataset.theme === "dark" ? "light" : "dark";
        setTheme(nextTheme);
    });
});

const settingsStorageKey = "novax_workspace_settings";
const defaultSettings = {
    theme: "dark",
    accent: "cyan",
    timeFormat: "24",
    activityRange: "12",
    cashFlowRange: "12",
    confirmDeletes: true
};

function getWorkspaceSettings() {
    try {
        const savedSettings = JSON.parse(localStorage.getItem(settingsStorageKey) || "{}");
        if (savedSettings && typeof savedSettings === "object") {
            delete savedSettings.dateFormat;
            delete savedSettings.startPage;
        }
        return { ...defaultSettings, ...savedSettings };
    } catch (error) {
        return { ...defaultSettings };
    }
}

function saveWorkspaceSettings(settings) {
    localStorage.setItem(settingsStorageKey, JSON.stringify(settings));
}

function syncWorkspaceSettingsControls(settings) {
    const themeSelect = $("settingTheme");
    if (themeSelect) themeSelect.value = settings.theme;
    const timeFormat = $("settingTimeFormat");
    if (timeFormat) timeFormat.value = settings.timeFormat;

    const activityRange = settings.activityRange === "6" ? 6 : 12;
    const activityRangeSelect = $("settingActivityRange");
    if (activityRangeSelect) activityRangeSelect.value = String(activityRange);
    const activityRangeDescription = $("settingActivityRangeDescription");
    if (activityRangeDescription) {
        activityRangeDescription.textContent =
            `${activityRange}-month illustrative chart · sample activity, not live reporting`;
    }

    const cashFlowRange = settings.cashFlowRange === "6" ? 6 : 12;
    const cashFlowRangeSelect = $("settingCashFlowRange");
    if (cashFlowRangeSelect) cashFlowRangeSelect.value = String(cashFlowRange);
    const cashFlowRangeDescription = $("settingCashFlowRangeDescription");
    if (cashFlowRangeDescription) {
        cashFlowRangeDescription.textContent =
            `Paid payments vs paid expenses · Last ${cashFlowRange} months · AFN`;
    }

    const confirmDeletes = $("settingConfirmDeletes");
    if (confirmDeletes) confirmDeletes.value = String(settings.confirmDeletes !== false);
    document.querySelectorAll(".accent-options button").forEach(button => {
        button.classList.toggle("active", button.dataset.accent === settings.accent);
        button.setAttribute("aria-pressed", String(button.dataset.accent === settings.accent));
    });
}

function applyWorkspaceSettings(settings) {
    const resolvedTheme = settings.theme === "system"
        ? (window.matchMedia("(prefers-color-scheme: light)").matches ? "light" : "dark")
        : settings.theme;
    setTheme(resolvedTheme);

    const accents = {
        cyan: ["#4de4f0", "#9470ff", "#ed6be8"],
        violet: ["#9470ff", "#4de4f0", "#ed6be8"],
        pink: ["#ed6be8", "#9470ff", "#4de4f0"],
        blue: ["#60a5fa", "#818cf8", "#22d3ee"],
        green: ["#4ade80", "#2dd4bf", "#a3e635"],
        orange: ["#fb923c", "#fbbf24", "#f472b6"],
        red: ["#fb7185", "#f97316", "#c084fc"],
        teal: ["#2dd4bf", "#38bdf8", "#a3e635"],
        white: resolvedTheme === "light"
            ? ["#64748b", "#475569", "#334155"]
            : ["#f8fafc", "#e2e8f0", "#cbd5e1"],
        black: resolvedTheme === "light"
            ? ["#111827", "#334155", "#475569"]
            : ["#94a3b8", "#cbd5e1", "#e2e8f0"]
    };
    const accent = accents[settings.accent] || accents.cyan;
    document.documentElement.style.setProperty("--cyan", accent[0]);
    document.documentElement.style.setProperty("--violet", accent[1]);
    document.documentElement.style.setProperty("--pink", accent[2]);

    syncWorkspaceSettingsControls(settings);
    const activityRange = settings.activityRange === "6" ? 6 : 12;
    const monthColumns = [...document.querySelectorAll(".bars .barcol")];
    monthColumns.forEach((column, index) => {
        column.hidden = index < monthColumns.length - activityRange;
    });
    const chartSubtitle = document.querySelector(".bars")?.closest(".panel")?.querySelector(".panelhead .sub");
    if (chartSubtitle) {
        chartSubtitle.textContent =
            `${activityRange}-month illustrative chart · sample activity, not live reporting`;
    }
    if (window.novaxAppInitialized) renderDashboardTrend();
}

function localDateString(date = new Date()) {
    const year = date.getFullYear();
    const month = String(date.getMonth() + 1).padStart(2, "0");
    const day = String(date.getDate()).padStart(2, "0");
    return `${year}-${month}-${day}`;
}

const today = localDateString();

const schema = {
    patients: {
        title: "Patients",
        singular: "patient",
        fields: [
            ["name", "Full name", "text", 1],
            ["gender", "Gender", "select", 1, ["Female", "Male"]],
            ["dob", "Date of birth", "date", 1],
            ["phone", "Phone number", "tel", 1],
            ["address", "Address", "text", 1],
            ["blood", "Blood group", "select", 0,
                ["A+", "A-", "B+", "B-", "AB+", "AB-", "O+", "O-"]]
        ]
    },

    doctors: {
        title: "Doctors",
        singular: "doctor",
        fields: [
            ["name", "Doctor name", "text", 1],
            ["specialty", "Specialization", "text", 1],
            ["phone", "Phone number", "tel", 1],
            ["email", "Email", "email", 1],
            ["departmentId", "Department", "ref:departments", 1]
        ]
    },

    departments: {
        title: "Departments",
        singular: "department",
        fields: [
            ["name", "Department name", "text", 1],
            ["location", "Location", "text", 1]
        ]
    },

    appointments: {
        title: "Appointments",
        singular: "appointment",
        fields: [
            ["patientId", "Patient", "ref:patients", 1],
            ["doctorId", "Doctor", "ref:doctors", 1],
            ["date", "Appointment date", "date", 1],
            ["time", "Appointment time", "time", 1],
            ["status", "Status", "select", 1,
                ["Scheduled", "Completed", "Cancelled"]]
        ]
    },

    prescriptions: {
        title: "Prescriptions",
        singular: "prescription",
        fields: [
            ["patientId", "Patient", "ref:patients", 1],
            ["doctorId", "Doctor", "ref:doctors", 1],
            ["date", "Prescription date", "date", 1]
        ]
    },

    medicines: {
        title: "Medicines",
        singular: "medicine",
        fields: [
            ["name", "Medicine name", "text", 1],
            ["quantity", "Quantity", "number", 1],
            ["price", "Unit price (AFN)", "number", 1],
            ["expiry", "Expiry date", "date", 1]
        ]
    },

    prescriptionMedicines: {
        title: "Prescription Medicines",
        singular: "prescription medicine",
        fields: [
            ["prescriptionId", "Prescription", "ref:prescriptions", 1],
            ["medicineId", "Medicine", "ref:medicines", 1],
            ["quantity", "Quantity prescribed", "number", 1],
            ["instructions", "Instructions / dosage", "text", 0]
        ]
    },

    payments: {
        title: "Payments",
        singular: "payment",
        fields: [
            ["patientId", "Patient", "ref:patients", 1],
            ["amount", "Amount (AFN)", "number", 1],
            ["date", "Payment date", "date", 1],
            ["method", "Payment method", "select", 1, ["Cash", "Card"]],
            ["status", "Payment status", "select", 1,
                ["Paid", "Pending"]]
        ]
    },

    expenses: {
        title: "Expenses",
        singular: "expense",
        fields: [
            ["category", "Expense category", "select", 1, [
                "Staff Salaries", "Medicine Purchases", "Medical Supplies",
                "Electricity", "Water", "Internet and Telephone",
                "Hospital Rent", "Equipment Purchase",
                "Equipment Maintenance", "Building Maintenance",
                "Cleaning Services", "Transportation", "Office Supplies",
                "Food and Kitchen Expenses", "Security Services", "Other"
            ]],
            ["description", "Description", "text", 1],
            ["amount", "Amount (AFN)", "number", 1],
            ["date", "Expense date", "date", 1],
            ["method", "Payment method", "select", 1,
            ["Cash", "Card", "Bank Transfer"]],
            ["status", "Payment status", "select", 1,
            ["Paid", "Pending"]],
            ["userId", "Recorded by user", "ref:users", 1]
        ]
    },

    users: {
        title: "Staff & Users",
        singular: "user",
        fields: [
            ["username", "Username", "text", 1],
            ["password", "Password", "password", 0],
            ["doctorId", "Linked doctor", "ref:doctors", 0],
            ["role", "Role", "select", 1,
                ["Admin", "Receptionist", "Doctor"]]
        ]
    },
};

const seed = {
    patients: [
        {id:1,name:"Amina Rahimi",gender:"Female",dob:"1998-04-12",phone:"0700 123 456",address:"Kandahar",blood:"O+"},
        {id:2,name:"Farid Ahmad",gender:"Male",dob:"1985-09-23",phone:"0701 234 567",address:"Kandahar",blood:"A+"},
        {id:3,name:"Laila Safi",gender:"Female",dob:"2002-01-08",phone:"0702 345 678",address:"Spin Boldak",blood:"B+"}
    ],

    departments: [
        {id:1,name:"Cardiology",location:"Block A · Floor 2"},
        {id:2,name:"Emergency",location:"Ground floor"},
        {id:3,name:"Pediatrics",location:"Block B · Floor 1"},
        {id:4,name:"General Medicine",location:"Block A · Floor 1"}
    ],

    doctors: [
        {id:1,name:"Ahmad Wali",specialty:"Cardiology",phone:"0703 111 222",email:"ahmad@example.com",departmentId:1},
        {id:2,name:"Maryam Azizi",specialty:"Emergency",phone:"0703 222 333",email:"maryam@example.com",departmentId:2},
        {id:3,name:"Omar Sediqi",specialty:"Pediatrics",phone:"0703 333 444",email:"omar@example.com",departmentId:3}
    ],

    appointments: [
        {id:1,patientId:1,doctorId:1,date:today,time:"09:00",status:"Scheduled"},
        {id:2,patientId:2,doctorId:2,date:today,time:"10:30",status:"Scheduled"},
        {id:3,patientId:3,doctorId:3,date:today,time:"11:00",status:"Completed"},
        {id:4,patientId:1,doctorId:2,date:today,time:"14:00",status:"Cancelled"}
    ],

    prescriptions: [
        {id:1,patientId:1,doctorId:1,date:today},
        {id:2,patientId:2,doctorId:2,date:today}
    ],

    medicines: [
        {id:1,name:"Paracetamol 500mg",quantity:240,price:2.5,expiry:"2027-06-30"},
        {id:2,name:"Amoxicillin 250mg",quantity:85,price:8,expiry:"2027-03-31"},
        {id:3,name:"Ibuprofen 200mg",quantity:120,price:4,expiry:"2027-01-15"},
        {id:4,name:"Oral Rehydration Salts",quantity:18,price:3,expiry:"2027-08-30"}
    ],

    prescriptionMedicines: [
        {id:1,prescriptionId:1,medicineId:1,quantity:2,instructions:"Take as directed by doctor"}
    ],

    payments: [
        {id:1,patientId:1,amount:1500,date:today,method:"Cash",status:"Paid"},
        {id:2,patientId:2,amount:2200,date:today,method:"Card",status:"Paid"},
        {id:3,patientId:3,amount:800,date:today,method:"Cash",status:"Pending"}
    ],

    users: [
        {id:1,username:"admin",role:"Admin"},
        {id:2,username:"reception01",role:"Receptionist"},
        {id:3,username:"doctor01",role:"Doctor"}
    ],

    expenses: [
        {id:1,category:"Medical Supplies",description:"Bandages and gloves",amount:4500,date:today,method:"Cash",status:"Paid",userId:1}
    ]
};

let db = {};
let currentPage = "dashboard";
let editing = null;

const $ = id => document.getElementById(id);

let workspaceSettings = getWorkspaceSettings();
let pendingWorkspaceSettings = { ...workspaceSettings };

function settingsAreDirty() {
    return pendingHospitalLogo !== localStorage.getItem(hospitalLogoStorageKey) ||
        Object.keys(defaultSettings).some(key =>
            pendingWorkspaceSettings[key] !== workspaceSettings[key]
        );
}

function updateSettingsStatus() {
    const status = $("settingsStatus");
    const statusText = $("settingsStatusText");
    const saveButton = $("saveSettings");
    const cancelButton = $("cancelSettings");
    const isDirty = settingsAreDirty();

    if (status) status.classList.toggle("unsaved", isDirty);
    if (statusText) statusText.textContent = isDirty
        ? "Unsaved changes"
        : "Preferences saved locally";
    if (saveButton) saveButton.disabled = !isDirty;
    if (cancelButton) cancelButton.disabled = !isDirty;
}

function updateWorkspaceSetting(key, value) {
    pendingWorkspaceSettings = { ...pendingWorkspaceSettings, [key]: value };
    syncWorkspaceSettingsControls(pendingWorkspaceSettings);
    updateSettingsStatus();
}

function savePendingWorkspaceSettings() {
    workspaceSettings = { ...pendingWorkspaceSettings };
    saveWorkspaceSettings(workspaceSettings);
    if (pendingHospitalLogo === null) {
        localStorage.removeItem(hospitalLogoStorageKey);
    } else {
        localStorage.setItem(hospitalLogoStorageKey, pendingHospitalLogo);
    }
    applyHospitalLogo(pendingHospitalLogo);
    applyWorkspaceSettings(workspaceSettings);
    updateSettingsStatus();
    if (window.novaxAppInitialized) render();
    toast("Settings saved.");
}

function cancelPendingWorkspaceSettings() {
    pendingWorkspaceSettings = { ...workspaceSettings };
    pendingHospitalLogo = localStorage.getItem(hospitalLogoStorageKey);
    applyHospitalLogo(pendingHospitalLogo);
    applyWorkspaceSettings(workspaceSettings);
    updateSettingsStatus();
    toast("Unsaved changes discarded.");
}

applyWorkspaceSettings(workspaceSettings);
updateSettingsStatus();

$("settingTheme")?.addEventListener("change", event => updateWorkspaceSetting("theme", event.target.value));

document.querySelectorAll(".accent-options button").forEach(button => {
    button.addEventListener("click", () => updateWorkspaceSetting("accent", button.dataset.accent));
});

$("changeHospitalLogo")?.addEventListener("click", () => $("hospitalLogoInput").click());
$("resetHospitalLogo")?.addEventListener("click", () => {
    pendingHospitalLogo = null;
    updateSettingsStatus();
    toast("Default logo selected. Save changes to apply.");
});

$("resetSettings")?.addEventListener("click", () => {
    pendingWorkspaceSettings = { ...defaultSettings };
    syncWorkspaceSettingsControls(pendingWorkspaceSettings);
    updateSettingsStatus();
    toast("Default preferences selected. Save changes to apply.");
});

$("saveSettings")?.addEventListener("click", savePendingWorkspaceSettings);
$("cancelSettings")?.addEventListener("click", cancelPendingWorkspaceSettings);

document.querySelectorAll("[data-theme-toggle]").forEach(button => {
    button.addEventListener("click", () => {
        const theme = document.documentElement.dataset.theme;
        workspaceSettings = { ...workspaceSettings, theme };
        pendingWorkspaceSettings = { ...pendingWorkspaceSettings, theme };
        saveWorkspaceSettings(workspaceSettings);
        applyWorkspaceSettings(workspaceSettings);
        syncWorkspaceSettingsControls(pendingWorkspaceSettings);
        updateSettingsStatus();
    });
});

$("settingTimeFormat")?.addEventListener("change", event => updateWorkspaceSetting("timeFormat", event.target.value));
$("settingActivityRange")?.addEventListener("change", event => updateWorkspaceSetting("activityRange", event.target.value));
$("settingCashFlowRange")?.addEventListener("change", event => updateWorkspaceSetting("cashFlowRange", event.target.value));
$("settingConfirmDeletes")?.addEventListener("change", event => updateWorkspaceSetting("confirmDeletes", event.target.value === "true"));

window.matchMedia("(prefers-color-scheme: light)").addEventListener?.("change", () => {
    if (workspaceSettings.theme === "system") {
        const pendingSettings = { ...pendingWorkspaceSettings };
        applyWorkspaceSettings(workspaceSettings);
        syncWorkspaceSettingsControls(pendingSettings);
    }
});

const esc = value =>
    String(value ?? "—").replace(/[&<>"']/g, char => ({
        "&": "&amp;",
        "<": "&lt;",
        ">": "&gt;",
        '"': "&quot;",
        "'": "&#39;"
    })[char]);

const fmt = value =>
    Number(value || 0).toLocaleString("en-US", {
        maximumFractionDigits: 2
    });

const LOW_STOCK_THRESHOLD = 25;

function formatSystemTime(time) {
    if (!time) return "—";
    const rawTime = String(time).trim();
    const match = rawTime.match(/^(\d{1,2}):(\d{2})(?::\d{2}(?:\.\d+)?)?\s*(AM|PM)?$/i);
    if (!match) return rawTime;

    let hours = Number(match[1]);
    const minutes = match[2];
    if (Number(minutes) > 59) return rawTime;
    const meridiem = match[3]?.toUpperCase();
    if (meridiem) {
        if (hours < 1 || hours > 12) return rawTime;
        hours = (hours % 12) + (meridiem === "PM" ? 12 : 0);
    } else if (hours > 23) {
        return rawTime;
    }

    if (getWorkspaceSettings().timeFormat === "12") {
        return `${hours % 12 || 12}:${minutes} ${hours >= 12 ? "PM" : "AM"}`;
    }
    return `${String(hours).padStart(2, "0")}:${minutes}`;
}

function timeFromDateTime(value) {
    const match = String(value ?? "").match(/^\d{4}-\d{2}-\d{2}[T ](\d{2}:\d{2}(?::\d{2})?)/);
    return match?.[1] || "";
}

function formatSystemDate(date) {
    if (!date) return "—";
    const parts = String(date).slice(0, 10).split("-");
    if (parts.length !== 3 || parts.some(part => !/^\d+$/.test(part))) return date;
    const [year, month, day] = parts;
    return `${year}-${month}-${day}`;
}

const rolePages = {
    Admin: ["dashboard", "patients", "doctors", "departments", "appointments", "prescriptions", "medicines", "prescriptionMedicines", "payments", "expenses", "users", "profile", "settings"],
    Doctor: ["dashboard", "appointments", "patients", "prescriptions", "prescriptionMedicines", "medicines", "profile", "settings"],
    Receptionist: ["dashboard", "patients", "doctors", "departments", "appointments", "payments", "profile", "settings"]
};

function currentRole() {
    return getCurrentAuthUser()?.role || "";
}

function canViewPage(page) {
    const pages = rolePages[currentRole()] || [];
    return page === "profile" ? pages.length > 0 : pages.includes(page);
}

function canManage(key) {
    if (currentRole() === "Admin") return true;
    if (currentRole() === "Doctor") {
        return ["prescriptions", "prescriptionMedicines"].includes(key);
    }
    return currentRole() === "Receptionist"
        && ["patients", "appointments", "payments"].includes(key);
}

function canViewResource(key) {
    return canViewPage(key);
}

function applyRolePermissions() {
    document.querySelectorAll("#nav [data-page], #settingsNav [data-page]").forEach(button => {
        button.hidden = !canViewPage(button.dataset.page);
    });
    document.querySelectorAll("#dataPages .page").forEach(section => {
        section.hidden = !canViewPage(section.id.replace("page-", ""));
    });
    document.querySelectorAll("#dataPages .page-create").forEach(button => {
        button.hidden = !canManage(button.closest(".page").id.replace("page-", ""));
    });
    if (currentPage && !canViewPage(currentPage)) {
        go("dashboard");
    }
}

async function loadData() {
    const resources = {
        departments: ["/api/departments", item => ({
            id: item.DEPARTMENT_ID, name: item.DEPARTMENT_NAME, location: item.LOCATION
        })],
        patients: ["/api/patients", item => ({
            id: item.PATIENT_ID, name: item.FULL_NAME, gender: item.GENDER,
            dob: String(item.DATE_OF_BIRTH).slice(0, 10), phone: item.PHONE_NUMBER,
            address: item.ADDRESS, blood: item.BLOOD_GROUP
        })],
        doctors: ["/api/doctors", item => ({
            id: item.doctorId, name: item.doctorName, specialty: item.specialization,
            phone: item.phoneNumber, email: item.email, departmentId: item.departmentId
        })],
        appointments: ["/api/appointments", item => ({
            id: item.appointmentId, patientId: item.patientId, doctorId: item.doctorId,
            date: item.appointmentDate, time: item.appointmentTime, status: item.status
        })],
        prescriptions: ["/api/prescriptions", item => ({
            id: item.prescriptionId, patientId: item.patientId, doctorId: item.doctorId,
            date: String(item.prescriptionDate).slice(0, 10)
        })],
        medicines: ["/api/medicines", item => ({
            id: item.medicineId, name: item.medicineName, quantity: item.quantity,
            price: item.unitPrice, expiry: String(item.expiryDate).slice(0, 10)
        })],
        prescriptionMedicines: ["/api/prescription-medicines", (item, index) => ({
            id: index + 1, prescriptionId: item.prescriptionId, medicineId: item.medicineId,
            quantity: item.quantity, instructions: item.instructions || ""
        })],
        payments: ["/api/payments", item => ({
            id: item.paymentId, patientId: item.patientId, amount: item.amount,
            date: String(item.paymentDate).slice(0, 10),
            time: item.paymentTime || timeFromDateTime(item.paymentDate),
            method: item.paymentMethod, status: item.paymentStatus
        })],
        expenses: ["/api/expenses", item => ({
            id: Number(item.expenseId), category: item.expenseCategory,
            description: item.description, amount: Number(item.amount),
            date: String(item.expenseDate).slice(0, 10),
            time: item.expenseTime || timeFromDateTime(item.expenseDate),
            method: item.paymentMethod,
            status: item.paymentStatus, userId: Number(item.userId)
        })],
        users: ["/api/users", item => ({
            id: Number(item.userId), username: item.username, role: item.role,
            doctorId: item.doctorId
        })]
    };

    Object.keys(schema).forEach(key => { db[key] = []; });
    const failures = [];

    for (const [key, [url, map]] of Object.entries(resources)) {
        if (!canViewResource(key)) continue;
        try {
            const response = await fetch(url);
            if (!response.ok) {
                throw new Error(`Could not load ${key} (${response.status}).`);
            }
            db[key] = (await response.json()).map(map);
        } catch (error) {
            console.error(`Loading ${key} failed:`, error);
            failures.push(key);
        }
    }

    if (failures.length) {
        const user = getCurrentAuthUser();
        const doctorId = Number(user?.doctorId);
        toast(currentRole() === "Doctor"
            && (!Number.isInteger(doctorId) || doctorId <= 0)
            ? "Your Doctor account has no linked doctor record. Ask an administrator to link it in Staff & Users."
            : "Could not load: " + failures.join(", ") + ".");
    }
}



async function saveDepartmentToAPI(record, isEditing, id) {
    const department = {
        departmentId: isEditing ? Number(id) : Number(record.id),
        departmentName: record.name,
        location: record.location
    };

    const url = isEditing
        ? `/api/departments/${id}`
        : "/api/departments";

    const response = await fetch(url, {
        method: isEditing ? "PUT" : "POST",
        headers: {
            "Content-Type": "application/json"
        },
        body: JSON.stringify(department)
    });

    if (!response.ok) {
        const message = await response.text();
        throw new Error(message || "Department operation failed.");
    }

    return true;
}


async function savePatientToAPI(record, isEditing, id) {
    const patient = {
        patientId: isEditing ? Number(id) : Number(record.id),
        fullName: record.name,
        gender: record.gender,
        dateOfBirth: record.dob,
        phoneNumber: record.phone,
        address: record.address,
        bloodGroup: record.blood
    };

    const url = isEditing
        ? `/api/patients/${id}`
        : "/api/patients";

    const response = await fetch(url, {
        method: isEditing ? "PUT" : "POST",
        headers: {
            "Content-Type": "application/json"
        },
        body: JSON.stringify(patient)
    });

    if (!response.ok) {
        const message = await response.text();
        throw new Error(message || "Patient operation failed.");
    }

    return true;
}



async function saveDoctorToAPI(record, isEditing, id) {
    const doctor = {
        doctorId: isEditing ? Number(id) : Number(record.id),
        doctorName: record.name,
        specialization: record.specialty,
        phoneNumber: record.phone,
        email: record.email,
        departmentId: Number(record.departmentId)
    };

    const url = isEditing
        ? `/api/doctors/${id}`
        : "/api/doctors";

    const response = await fetch(url, {
        method: isEditing ? "PUT" : "POST",
        headers: {
            "Content-Type": "application/json"
        },
        body: JSON.stringify(doctor)
    });

    if (!response.ok) {
        const message = await response.text();
        throw new Error(message || "Doctor operation failed.");
    }

    return true;
}



async function saveAppointmentToAPI(record, isEditing, id) {
    const appointment = {
        appointmentId: isEditing ? Number(id) : Number(record.id),
        patientId: Number(record.patientId),
        doctorId: Number(record.doctorId),
        appointmentDate: record.date,
        appointmentTime: record.time,
        status: record.status
    };

    const url = isEditing
        ? `/api/appointments/${id}`
        : "/api/appointments";

    const response = await fetch(url, {
        method: isEditing ? "PUT" : "POST",
        headers: {
            "Content-Type": "application/json"
        },
        body: JSON.stringify(appointment)
    });

    if (!response.ok) {
        const message = await response.text();
        throw new Error(message || "Appointment operation failed.");
    }

    return true;
}


async function savePrescriptionToAPI(record, isEditing, id) {
    const prescription = {
        prescriptionId: isEditing ? Number(id) : Number(record.id),
        patientId: Number(record.patientId),
        doctorId: Number(record.doctorId),
        prescriptionDate: record.date
    };

    const url = isEditing
        ? `/api/prescriptions/${id}`
        : "/api/prescriptions";

    const response = await fetch(url, {
        method: isEditing ? "PUT" : "POST",
        headers: {
            "Content-Type": "application/json"
        },
        body: JSON.stringify(prescription)
    });

    if (!response.ok) {
        const message = await response.text();
        throw new Error(message || "Prescription operation failed.");
    }

    return true;
}



async function saveMedicineToAPI(record, isEditing, id) {
    const medicine = {
        medicineId: isEditing ? Number(id) : Number(record.id),
        medicineName: record.name,
        quantity: Number(record.quantity),
        unitPrice: Number(record.price),
        expiryDate: record.expiry
    };

    const url = isEditing
        ? `/api/medicines/${id}`
        : "/api/medicines";

    const response = await fetch(url, {
        method: isEditing ? "PUT" : "POST",
        headers: {
            "Content-Type": "application/json"
        },
        body: JSON.stringify(medicine)
    });

    if (!response.ok) {
        const message = await response.text();
        throw new Error(message || "Medicine operation failed.");
    }

    return true;
}


async function savePrescriptionMedicineToAPI(
    record,
    isEditing,
    existingRecord = null
) {
    const payload = {
        prescriptionId: Number(record.prescriptionId),
        medicineId: Number(record.medicineId),
        quantity: Number(record.quantity),
        instructions: record.instructions || null
    };

    let url = "/api/prescription-medicines";
    let method = "POST";

    if (isEditing) {
        url += `/${existingRecord.prescriptionId}/${existingRecord.medicineId}`;
        method = "PUT";
    }

    const response = await fetch(url, {
        method,
        headers: {
            "Content-Type": "application/json"
        },
        body: JSON.stringify(payload)
    });

    if (!response.ok) {
        const error = await response.text();
        throw new Error(error || "Failed to save prescription medicine");
    }

    return response.text();
}



async function savePaymentToAPI(record, isEditing, id) {
    const payment = {
        paymentId: isEditing ? Number(id) : Number(record.id),
        patientId: Number(record.patientId),
        amount: Number(record.amount),
        paymentDate: record.date,
        paymentMethod: record.method,
        paymentStatus: record.status
    };

    const url = isEditing
        ? `/api/payments/${id}`
        : "/api/payments";

    const response = await fetch(url, {
        method: isEditing ? "PUT" : "POST",
        headers: {
            "Content-Type": "application/json"
        },
        body: JSON.stringify(payment)
    });

    if (!response.ok) {
        throw new Error(
            await response.text() || "Payment operation failed."
        );
    }

    return true;
}

async function saveExpenseToAPI(record, isEditing, id) {
    const payload = {
        expenseId: isEditing ? Number(id) : Number(record.id),
        expenseCategory: record.category,
        description: record.description,
        amount: Number(record.amount),
        expenseDate: record.date,
        paymentMethod: record.method,
        paymentStatus: record.status,
        userId: Number(record.userId)
    };

    const response = await fetch(
        isEditing ? `/api/expenses/${id}` : "/api/expenses",
        {
            method: isEditing ? "PUT" : "POST",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify(payload)
        }
    );

    if (!response.ok) {
        throw new Error(await response.text());
    }
}



async function saveUserToAPI(record, isEditing, id) {
    const payload = {
        userId: isEditing ? Number(id) : Number(record.id),
        username: record.username,
        role: record.role,
        doctorId: record.role !== "Doctor"
            || record.doctorId == null || record.doctorId === ""
            ? null
            : Number(record.doctorId)
    };

    // Send password only when creating or changing it
    if (!isEditing || record.password?.trim()) {
        payload.password = record.password;
    }

    const response = await fetch(
        isEditing ? `/api/users/${id}` : "/api/users",
        {
            method: isEditing ? "PUT" : "POST",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify(payload)
        }
    );

    if (!response.ok) {
        throw new Error(await response.text());
    }
}



function get(bucket, id) {
    return (db[bucket] || []).find(
        item => Number(item.id) === Number(id)
    );
}

function refLabel(bucket, id) {
    const item = get(bucket, id);

    return item
        ? (item.name || item.username || ("ID " + id))
        : "Missing record";
}

function initials(value) {
    return String(value || "?")
        .split(/\s+/)
        .map(part => part[0])
        .slice(0, 2)
        .join("")
        .toUpperCase();
}

function person(name, subtitle) {
    return `
        <div class="person">
            <div class="personicon">${esc(initials(name))}</div>
            <div>${esc(name)}<small>${esc(subtitle)}</small></div>
        </div>`;
}

function statusPill(value) {
    const status = String(value || "");

    const type =
        /paid|completed|admin/i.test(status) ? "good" :
        /pending|scheduled|doctor|receptionist/i.test(status) ? "warn" :
        /cancel|failed/i.test(status) ? "bad" : "";

    return `<span class="pill ${type}">${esc(status)}</span>`;
}

function description(key) {
    return {
        patients: "Manage patient details and contact information.",
        doctors: "Manage doctors and their departments.",
        departments: "Manage hospital departments and locations.",
        appointments: "Manage appointments, dates and statuses.",
        prescriptions: "Manage prescriptions linked to patients and doctors.",
        medicines: "Manage medicine stock, prices and expiry dates.",
        prescriptionMedicines: "Link prescribed medicines to prescriptions.",
        payments: "Manage patient payments and payment status.",
        expenses: "Track hospital expenses and staff records.",
        users: "Manage staff usernames and roles."
    }[key];
}

function headers(key) {
    return {
        patients: ["Patient", "Patient ID", "Gender", "Date of birth", "Phone", "Blood group", "Address"],
        doctors: ["Doctor", "Doctor ID", "Specialization", "Department", "Phone", "Email"],
        departments: ["Department ID", "Department", "Location"],
        appointments: ["Appointment ID", "Patient", "Doctor", "Date", "Time", "Status"],
        prescriptions: ["Prescription ID", "Patient", "Doctor", "Date"],
        medicines: ["Medicine ID", "Medicine", "Quantity", "Unit price", "Expiry date", "Stock status"],
        prescriptionMedicines: ["Record ID", "Prescription ID", "Medicine", "Quantity", "Instructions"],
        payments: ["Payment ID", "Patient", "Amount (AFN)", "Date", "Method", "Status"],
        expenses: ["Expense ID", "Category", "Description", "Amount (AFN)", "Date", "Method", "Status", "Recorded by"],
        users: ["User ID", "Username", "Role", "Access"]
    }[key];
}

function buildPages() {
    $("dataPages").innerHTML = Object.entries(schema).map(([key, config]) => `
        <section class="page" id="page-${key}">
            <div class="intro">
                <div>
                    <div class="eyebrow">Popal · Record management</div>
                    <h1>${config.title}</h1>
                    <p>${description(key)}</p>
                </div>
                <button class="btn primary page-create" onclick="openForm('${key}')">
                    ＋ Add ${config.singular}
                </button>
            </div>

            <div class="panel tablepanel">
                <div class="panelhead">
                    <div>
                        <h2>${config.title} directory</h2>
                        <div class="sub">Create, view, edit, search and delete records</div>
                    </div>
                    <div class="tools">
                        <input class="input local-search"
                            data-table="${key}Table"
                            placeholder="Search ${config.title.toLowerCase()}...">
                    </div>
                </div>

                <div class="tablewrap">
                    <table>
                        <thead>
                            <tr>
                                ${headers(key).map(header => `<th>${header}</th>`).join("")}
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody id="${key}Table"></tbody>
                    </table>
                </div>
            </div>
        </section>
    `).join("");
}

function rowCells(key, item) {
    switch (key) {
        case "patients":
            return [
                person(item.name, "Patient record"),
                "PT-" + String(item.id).padStart(3, "0"),
                esc(item.gender),
                esc(item.dob),
                esc(item.phone),
                statusPill(item.blood || "Not set"),
                esc(item.address)
            ];

        case "doctors":
            return [
                person(item.name, item.email),
                "DR-" + String(item.id).padStart(3, "0"),
                esc(item.specialty),
                esc(refLabel("departments", item.departmentId)),
                esc(item.phone),
                esc(item.email)
            ];

        
        case "departments":
        return [
            "DP-" + String(item.id).padStart(3, "0"),
            esc(item.name),
            esc(item.location)
        ];


        case "appointments":
            return [
                "AP-" + String(item.id).padStart(3, "0"),
                esc(refLabel("patients", item.patientId)),
                esc(refLabel("doctors", item.doctorId)),
                esc(formatSystemDate(item.date)),
                esc(formatSystemTime(item.time)),
                statusPill(item.status)
            ];

        case "prescriptions":
            return [
                "PR-" + String(item.id).padStart(3, "0"),
                esc(refLabel("patients", item.patientId)),
                esc(refLabel("doctors", item.doctorId)),
                esc(formatSystemDate(item.date))
            ];

        case "medicines":
            return [
                "MD-" + String(item.id).padStart(3, "0"),
                esc(item.name),
                fmt(item.quantity),
                fmt(item.price) + " AFN",
                esc(item.expiry),
                statusPill(Number(item.quantity) < LOW_STOCK_THRESHOLD ? "Low stock" : "In stock")
            ];

        case "prescriptionMedicines":
            return [
                "PM-" + String(item.id).padStart(3, "0"),
                "PR-" + String(item.prescriptionId).padStart(3, "0"),
                esc(refLabel("medicines", item.medicineId)),
                fmt(item.quantity),
                esc(item.instructions || "—")
            ];

        case "payments":
            return [
                "PY-" + String(item.id).padStart(3, "0"),
                esc(refLabel("patients", item.patientId)),
                fmt(item.amount),
                esc(formatSystemDate(item.date)),
                esc(item.method),
                statusPill(item.status)
            ];

        case "expenses":
            return [
                "EX-" + String(item.id).padStart(3, "0"),
                esc(item.category),
                esc(item.description),
                fmt(item.amount),
                esc(formatSystemDate(item.date)),
                esc(item.method),
                statusPill(item.status),
                esc(refLabel("users", item.userId))
            ];

        case "users":
            return [
                "US-" + String(item.id).padStart(3, "0"),
                person(item.username, "Staff account"),
                statusPill(item.role),
                statusPill("Active")
            ];
    }

    return [];
}

function render() {
    Object.keys(schema).forEach(key => {
        const body = $(key + "Table");
        if (!body) return;

        body.innerHTML = db[key].map(item => `
            <tr>
                ${rowCells(key, item).map(value => `<td>${value ?? "—"}</td>`).join("")}
                <td>
                    <div style="display:flex;gap:6px">
                        ${canManage(key) || (currentRole() === "Doctor" && key === "appointments") ? `
                        <button class="btn small"
                            onclick="editRecord('${key}',${item.id})">${currentRole() === "Doctor" && key === "appointments" ? "Update status" : "✎ Edit"}</button>
                        ` : ""}
                        ${canManage(key) ? `
                        <button class="btn danger small"
                            onclick="deleteRecord('${key}',${item.id})">Delete</button>
                        ` : ""}
                    </div>
                </td>
            </tr>
        `).join("") || `
            <tr>
                <td class="empty" colspan="${headers(key).length + 1}">
                    No records yet. Add a new record to get started.
                </td>
            </tr>`;
    });

    $("sPatients").textContent = db.patients.length;
    $("sDoctors").textContent = db.doctors.length;
    $("sAppointments").textContent = db.appointments.length;
    const medicineUnits = db.medicines.reduce((total, item) => {
        const quantity = Number(item.quantity);
        return total + (Number.isFinite(quantity) && quantity > 0 ? quantity : 0);
    }, 0);
    $("sMedicineUnits").textContent = fmt(medicineUnits);
    $("sMedicineTypes").textContent = fmt(db.medicines.length);
    $("sMedicineLowStock").textContent = fmt(db.medicines.filter(item => {
        const quantity = Number(item.quantity);
        return Number.isFinite(quantity) && quantity < LOW_STOCK_THRESHOLD;
    }).length);

    const sumByStatus = (records, status) => records.reduce((total, record) => {
        const amount = Number(record.amount);
        return String(record.status).trim().toLowerCase() === status
            && Number.isFinite(amount) && amount > 0
            ? total + amount
            : total;
    }, 0);
    $("sPaymentsPaid").textContent = fmt(sumByStatus(db.payments, "paid")) + " AFN";
    $("sPaymentsPending").textContent = fmt(sumByStatus(db.payments, "pending")) + " AFN";
    $("sExpensesPaid").textContent = fmt(sumByStatus(db.expenses, "paid")) + " AFN";
    $("sExpensesPending").textContent = fmt(sumByStatus(db.expenses, "pending")) + " AFN";

    $("sDoctors").closest(".stat").hidden = !canViewPage("doctors");
    $("sMedicineUnits").closest(".stat").hidden = !canViewPage("medicines");
    $("sPaymentsPaid").closest(".stat").hidden = !canViewPage("payments");
    $("sPaymentsPending").closest(".stat").hidden = !canViewPage("payments");
    $("sExpensesPaid").closest(".stat").hidden = !canViewPage("expenses");
    $("sExpensesPending").closest(".stat").hidden = !canViewPage("expenses");

    const counts = {
        Scheduled: 0,
        Completed: 0,
        Cancelled: 0
    };

    db.appointments.forEach(appointment => {
        if (counts[appointment.status] !== undefined) {
            counts[appointment.status]++;
        }
    });

    $("apptTotal").textContent = db.appointments.length;
    $("cScheduled").textContent = counts.Scheduled;
    $("cCompleted").textContent = counts.Completed;
    $("cCancelled").textContent = counts.Cancelled;

    renderDashboardTrend();
    document.querySelectorAll(".local-search").forEach(filterTable);
}

function renderDashboardTrend() {
    const chart = $("dashboardTrendChart");
    const legend = $("dashboardTrendLegend");
    if (!chart || !legend) return;

    const monthCount = workspaceSettings.cashFlowRange === "6" ? 6 : 12;
    const now = new Date();
    const months = Array.from({ length: monthCount }, (_, index) => {
        const month = new Date(now.getFullYear(), now.getMonth() - monthCount + index + 1, 1);
        const year = month.getFullYear();
        const monthNumber = String(month.getMonth() + 1).padStart(2, "0");
        return {
            key: `${year}-${monthNumber}`,
            label: month.toLocaleString("en-US", { month: "short" }),
            year
        };
    });
    const monthIndexes = new Map(months.map((month, index) => [month.key, index]));
    const recordsByStatus = (records, status, valueKey) => {
        const grouped = Array.from({ length: monthCount }, () => []);
        records.forEach(record => {
            if (String(record.status ?? "").trim().toLowerCase() !== status) return;

            const date = String(record.date ?? "").slice(0, 10);
            if (!/^\d{4}-\d{2}-\d{2}$/.test(date)) return;
            const monthIndex = monthIndexes.get(date.slice(0, 7));
            if (monthIndex === undefined) return;

            const value = Number(record[valueKey]);
            if (Number.isFinite(value) && value > 0) grouped[monthIndex].push(record);
        });
        return grouped;
    };
    const valueByStatus = (records, status, valueKey) => {
        const recordsByMonth = recordsByStatus(records, status, valueKey);
        return {
            recordsByMonth,
            values: recordsByMonth.map(monthRecords =>
                monthRecords.reduce((sum, record) => sum + Number(record[valueKey]), 0)
            )
        };
    };
    const appointmentsByStatus = status => {
        const recordsByMonth = Array.from({ length: monthCount }, () => []);
        db.appointments.forEach(appointment => {
            if (String(appointment.status ?? "").trim().toLowerCase() !== status.toLowerCase()) return;

            const date = String(appointment.date ?? "").slice(0, 10);
            if (!/^\d{4}-\d{2}-\d{2}$/.test(date)) return;
            const monthIndex = monthIndexes.get(date.slice(0, 7));
            if (monthIndex !== undefined) recordsByMonth[monthIndex].push(appointment);
        });
        return {
            recordsByMonth,
            values: recordsByMonth.map(monthRecords => monthRecords.length)
        };
    };

    let title;
    let subtitle;
    let series;
    let isCurrency = false;
    const rangeLabel = `Last ${monthCount} months`;

    if (canViewPage("payments") && canViewPage("expenses")) {
        title = "Monthly cash flow";
        subtitle = `Paid payments vs paid expenses · ${rangeLabel} · AFN`;
        isCurrency = true;
        series = [
            { label: "Paid payments", color: "var(--cyan)", kind: "payment", ...valueByStatus(db.payments, "paid", "amount") },
            { label: "Paid expenses", color: "var(--violet)", kind: "expense", ...valueByStatus(db.expenses, "paid", "amount") }
        ];
    } else if (canViewPage("payments")) {
        title = "Monthly payments";
        subtitle = `Paid vs pending payments · ${rangeLabel} · AFN`;
        isCurrency = true;
        series = [
            { label: "Paid", color: "var(--cyan)", kind: "payment", ...valueByStatus(db.payments, "paid", "amount") },
            { label: "Pending", color: "var(--violet)", kind: "payment", ...valueByStatus(db.payments, "pending", "amount") }
        ];
    } else {
        title = "Monthly appointments";
        subtitle = `Appointments by status · ${rangeLabel}`;
        series = [
            { label: "Scheduled", color: "var(--cyan)", kind: "appointment", ...appointmentsByStatus("Scheduled") },
            { label: "Completed", color: "var(--violet)", kind: "appointment", ...appointmentsByStatus("Completed") },
            { label: "Cancelled", color: "var(--pink)", kind: "appointment", ...appointmentsByStatus("Cancelled") }
        ];
    }

    const recordDateTime = record => {
        const date = String(record.date ?? "").slice(0, 10);
        const match = date.match(/^(\d{4})-(\d{2})-(\d{2})$/);
        const dateLabel = match
            ? new Date(Number(match[1]), Number(match[2]) - 1, Number(match[3]))
                .toLocaleDateString("en-US", { month: "short", day: "numeric" })
            : formatSystemDate(record.date);
        const time = record.time || timeFromDateTime(record.date);
        return time ? `${dateLabel} · ${formatSystemTime(time)}` : dateLabel;
    };
    const recordTooltip = (kind, record) => {
        if (kind === "payment") {
            return `${recordDateTime(record)} · ${refLabel("patients", record.patientId)} · ${fmt(record.amount)} AFN`;
        }
        if (kind === "expense") {
            return `${recordDateTime(record)} · ${record.category || "Expense"} · ${fmt(record.amount)} AFN`;
        }
        return `${recordDateTime(record)} · ${refLabel("patients", record.patientId)} · ${record.status || "Appointment"}`;
    };

    $("dashboardTrendTitle").textContent = title;
    $("dashboardTrendSubtitle").textContent = subtitle;
    chart.setAttribute("aria-label", `${title}. ${subtitle}.`);

    const width = Math.max(chart.clientWidth, 320);
    const height = 280;
    const left = 58;
    const right = 18;
    const top = 24;
    const bottom = 42;
    const plotWidth = width - left - right;
    const plotHeight = height - top - bottom;
    const plotBottom = top + plotHeight;
    const largestValue = Math.max(0, ...series.flatMap(item => item.values));
    const rawStep = largestValue / 4;
    const magnitude = 10 ** Math.floor(Math.log10(Math.max(rawStep, 1)));
    const step = largestValue === 0
        ? 1
        : isCurrency
            ? Math.ceil(rawStep / magnitude) * magnitude
            : Math.max(1, Math.ceil(rawStep));
    const axisMaximum = step * 4;
    const gradients = series.map((item, index) => `
        <linearGradient id="dashboardTrendArea${index}" x1="0" y1="0" x2="0" y2="1">
            <stop offset="0%" stop-color="${item.color}" stop-opacity=".25"></stop>
            <stop offset="100%" stop-color="${item.color}" stop-opacity=".015"></stop>
        </linearGradient>
    `).join("");
    const gridLines = Array.from({ length: 5 }, (_, index) => {
        const y = plotBottom - index * plotHeight / 4;
        const value = step * index;
        return `
            <line class="trend-gridline" x1="${left}" y1="${y}" x2="${width - right}" y2="${y}"></line>
            <text class="trend-axis-label" x="${left - 12}" y="${y + 4}" text-anchor="end">${fmt(value)}</text>
        `;
    }).join("");
    const xForMonth = index => left + index * plotWidth / (monthCount - 1);
    const lineCharts = series.map((item, seriesIndex) => {
        const points = item.values.map((value, index) => ({
            x: xForMonth(index),
            y: plotBottom - value / axisMaximum * plotHeight,
            value,
            month: months[index],
            records: item.recordsByMonth[index]
        }));
        const linePath = points.map((point, index) =>
            `${index === 0 ? "M" : "L"} ${point.x} ${point.y}`
        ).join(" ");
        const areaPath = `${linePath} L ${points[points.length - 1].x} ${plotBottom} L ${points[0].x} ${plotBottom} Z`;
        const unit = isCurrency ? " AFN" : " appointments";
        const markers = points.map(point => {
            const tooltip = [
                `${point.month.label} ${point.month.year} · ${item.label}: ${fmt(point.value)}${unit}`,
                ...point.records.map(record => recordTooltip(item.kind, record))
            ].join("\n");
            return `
            <circle class="trend-point" cx="${point.x}" cy="${point.y}" r="3.5" fill="${item.color}">
                <title>${esc(tooltip)}</title>
            </circle>
        `;
        }).join("");
        return `
            <path class="trend-area" d="${areaPath}" fill="url(#dashboardTrendArea${seriesIndex})"></path>
            <path class="trend-line" d="${linePath}" stroke="${item.color}"></path>
            ${markers}
        `;
    }).join("");
    const monthLabels = months.map((month, index) => `
        <text class="trend-month-label" x="${xForMonth(index)}" y="${height - 14}" text-anchor="middle">${esc(month.label)}</text>
    `).join("");
    const hasActivity = series.some(item => item.values.some(value => value > 0));
    const emptyMessage = hasActivity ? "" : `
        <text class="trend-empty-label" x="${left + plotWidth / 2}" y="${top + plotHeight / 2}" text-anchor="middle">
            No recorded activity in this period
        </text>
    `;

    chart.innerHTML = `
        <svg class="trend-svg" viewBox="0 0 ${width} ${height}" role="img"
            aria-labelledby="dashboardTrendSvgTitle dashboardTrendSvgDescription">
            <title id="dashboardTrendSvgTitle">${esc(title)}</title>
            <desc id="dashboardTrendSvgDescription">${esc(subtitle)}</desc>
            <defs>${gradients}</defs>
            ${gridLines}
            ${lineCharts}
            ${monthLabels}
            ${emptyMessage}
        </svg>
    `;
    legend.innerHTML = series.map(item => `
        <span><i style="background:${item.color}"></i>${esc(item.label)}</span>
    `).join("");
}

let dashboardTrendResizeFrame = 0;
window.addEventListener("resize", () => {
    if (!window.novaxAppInitialized || !Array.isArray(db.appointments)) return;

    cancelAnimationFrame(dashboardTrendResizeFrame);
    dashboardTrendResizeFrame = requestAnimationFrame(renderDashboardTrend);
});

function go(page) {
    if (!canViewPage(page)) {
        toast("Your role does not have access to that page.");
        return;
    }

    currentPage = page;

    document.querySelectorAll(".page").forEach(section => {
        section.classList.toggle("active", section.id === "page-" + page);
    });

    document.querySelectorAll("#nav button, #settingsNav button").forEach(button => {
        button.classList.toggle("active", button.dataset.page === page);
    });

    $("crumb").textContent =
        page === "dashboard" ? "Dashboard"
        : page === "profile" ? "My Profile"
        : page === "settings" ? "Settings"
        : schema[page]?.title || page;

    if (page === "profile") {
        const user = getCurrentAuthUser();
        if (user && String(user.userId) !== activeProfileUserId) {
            populateProfile(user);
        }
    }

    const mainContent = document.querySelector("#mainApp > main");
    if (mainContent) mainContent.scrollTop = 0;
    if (page === "dashboard" && $("dashboardScroll")) {
        $("dashboardScroll").scrollTop = 0;
        renderDashboardTrend();
    }
    if (page === "settings" && $("settingsScroll")) {
        $("settingsScroll").scrollTop = 0;
    }
    window.scrollTo({ top: 0, behavior: "smooth" });
}

document.querySelectorAll(".side nav").forEach(nav => {
    nav.addEventListener("click", event => {
        const button = event.target.closest("[data-page]");
        if (button) go(button.dataset.page);
    });
});

function filterTable(input) {
    if (!input) return;

    const body = $(input.dataset.table);
    if (!body) return;

    const query = input.value.toLowerCase();

    [...body.rows].forEach(row => {
        row.style.display =
            row.innerText.toLowerCase().includes(query) ? "" : "none";
    });
}

document.addEventListener("input", event => {
    if (event.target.matches(".local-search")) {
        filterTable(event.target);
    }
});

function updateAppointmentDateConstraints() {
    const dateInput = $("fields").querySelector('[name="date"]');
    const timeInput = $("fields").querySelector('[name="time"]');
    const statusInput = $("fields").querySelector('[name="status"]');
    if (!dateInput || !timeInput || !statusInput) return;

    dateInput.removeAttribute("min");
    dateInput.removeAttribute("max");
    timeInput.removeAttribute("min");
    timeInput.removeAttribute("max");

    const now = new Date();
    const todayDate = localDateString(now);
    if (statusInput.value === "Scheduled") {
        dateInput.min = todayDate;
        if (dateInput.value === todayDate) {
            const earliest = new Date(now);
            if (earliest.getSeconds() || earliest.getMilliseconds()) {
                earliest.setMinutes(earliest.getMinutes() + 1);
            }
            timeInput.min =
                String(earliest.getHours()).padStart(2, "0") + ":" +
                String(earliest.getMinutes()).padStart(2, "0");
        }
    } else if (statusInput.value === "Completed") {
        dateInput.max = todayDate;
        if (dateInput.value === todayDate) {
            timeInput.max =
                String(now.getHours()).padStart(2, "0") + ":" +
                String(now.getMinutes()).padStart(2, "0");
        }
    }
}

function appointmentDateRuleError(date, time, status) {
    const appointmentAt = new Date(`${date}T${time}`);
    if (Number.isNaN(appointmentAt.getTime())) {
        return "Enter a valid appointment date and time.";
    }

    const now = new Date();
    if (status === "Scheduled" && appointmentAt < now) {
        return "A scheduled appointment cannot be in the past.";
    }
    if (status === "Completed" && appointmentAt > now) {
        return "An appointment cannot be completed before its date and time.";
    }
    return "";
}

function optionsFor(bucket) {
    return (db[bucket] || []).map(item => ({
        value: item.id,
        label: item.name || item.username || schema[bucket].singular
    }));
}

function openForm(key, id = null) {
    const doctorStatusEdit = currentRole() === "Doctor"
        && key === "appointments" && id !== null;
    if (!canManage(key) && !doctorStatusEdit) {
        toast("Your role cannot manage this record.");
        return;
    }

    editing = id === null ? null : { key, id };

    const config = schema[key];
    if (!config) return;

    $("modalTitle").textContent =
        (id === null ? "Create " : "Update ") + config.singular;

    const fields = doctorStatusEdit
        ? config.fields.filter(([name]) => name === "status")
        : config.fields;

    $("fields").innerHTML = fields.map(field => {
        const [name, label, type, required, options] = field;
        const value = id === null ? "" : (get(key, id)?.[name] ?? "");

        // Password is required only when creating a user
        const isPassword = key === "users" && name === "password";
        const isRequired = isPassword ? id === null : required;

        let control;

        if (type.startsWith("ref:")) {
            const bucket = type.slice(4);

            control = `
                <select class="input" name="${name}" ${isRequired ? "required" : ""}>
                    <option value="">Choose ${label.toLowerCase()}...</option>
                    ${optionsFor(bucket).map(option => `
                        <option value="${option.value}"
                            ${String(value) === String(option.value) ? "selected" : ""}>
                            ${esc(option.label)}
                        </option>
                    `).join("")}
                </select>`;
        } else if (type === "select") {
            control = `
                <select class="input" name="${name}" ${isRequired ? "required" : ""}>
                    <option value="">Choose...</option>
                    ${options.map(option => `
                        <option value="${esc(option)}"
                            ${String(value) === option ? "selected" : ""}>
                            ${esc(option)}
                        </option>
                    `).join("")}
                </select>`;
        } else {
            const dateHasNoFutureLimit =
                (key === "patients" && name === "dob") ||
                (["prescriptions", "payments", "expenses"].includes(key)
                    && name === "date");
            const dateLimit = type === "date" && dateHasNoFutureLimit
                ? `max="${localDateString()}"`
                : "";
            control = `
                <input class="input" name="${name}" type="${type}"
                    value="${isPassword ? "" : esc(value)}"
                    ${isPassword && id !== null ? 'placeholder="Leave blank to keep current password"' : ""}
                    ${type === "number" ? 'min="0" step="any"' : ""}
                    ${dateLimit}
                    ${isRequired ? "required" : ""}>`;
        }

        return `
            <div class="field">
                <label>${esc(label)}${isRequired ? " *" : ""}</label>
                ${control}
            </div>`;
    }).join("");

    if (key === "users") {
        const roleField = $("fields").querySelector('[name="role"]');
        const doctorField = $("fields").querySelector('[name="doctorId"]').closest(".field");
        const doctorSelect = doctorField.querySelector("select");
        const updateDoctorField = () => {
            const isDoctor = roleField.value === "Doctor";
            doctorField.hidden = !isDoctor;
            doctorSelect.required = isDoctor;
        };
        roleField.addEventListener("change", updateDoctorField);
        updateDoctorField();
    }

    if (key === "appointments" && !doctorStatusEdit) {
        const dateInput = $("fields").querySelector('[name="date"]');
        const statusInput = $("fields").querySelector('[name="status"]');
        dateInput.addEventListener("change", updateAppointmentDateConstraints);
        statusInput.addEventListener("change", updateAppointmentDateConstraints);
        updateAppointmentDateConstraints();
    }

    $("modal").classList.add("show");
}

function closeForm() {
    $("modal").classList.remove("show");
    editing = null;
}

function editRecord(key, id) {
    openForm(key, id);
}

function toast(message) {
    $("toast").textContent = message;
    $("toast").classList.add("show");

    clearTimeout(window.novaxToast);

    window.novaxToast = setTimeout(() => {
        $("toast").classList.remove("show");
    }, 2700);
}

const dependentLinks = {
    patients: [
        ["appointments", "patientId"],
        ["prescriptions", "patientId"],
        ["payments", "patientId"]
    ],
    doctors: [
        ["appointments", "doctorId"],
        ["prescriptions", "doctorId"]
    ],
    departments: [
        ["doctors", "departmentId"]
    ],
    prescriptions: [
        ["prescriptionMedicines", "prescriptionId"]
    ],
    medicines: [
        ["prescriptionMedicines", "medicineId"]
    ],
    users: [
        ["expenses", "userId"]
    ]
};

function collectDeleteTree(bucket, id, seen = new Set(), result = []) {
    const key = bucket + ":" + Number(id);

    if (seen.has(key)) return result;
    seen.add(key);

    (dependentLinks[bucket] || []).forEach(([childBucket, field]) => {
        (db[childBucket] || [])
            .filter(item => Number(item[field]) === Number(id))
            .forEach(item => {
                collectDeleteTree(childBucket, item.id, seen, result);
            });
    });

    result.push({ bucket, id: Number(id) });
    return result;
}

async function deleteRecord(bucket, id) {
    if (!get(bucket, id)) {
        toast("Record not found. Refresh the page and try again.");
        return;
    }


// Delete users directly from Oracle
if (bucket === "users") {
    if (getWorkspaceSettings().confirmDeletes !== false
            && !window.confirm("Delete this user? This cannot be undone.")) {
        return;
    }

    try {
        const response = await fetch(`/api/users/${id}`, {
            method: "DELETE"
        });

        if (!response.ok) {
            throw new Error(
                await response.text() || "User deletion failed."
            );
        }

        const refreshResponse = await fetch("/api/users");

        if (!refreshResponse.ok) {
            throw new Error("Could not refresh users.");
        }

        db.users = (await refreshResponse.json()).map(item => ({
            id: Number(item.userId),
            username: item.username,
            role: item.role,
            doctorId: item.doctorId
        }));

        render();
        toast("User deleted successfully.");

    } catch (error) {
        console.error(error);
        toast("User delete failed: " + error.message);
    }

    return;
}


    const tree = bucket === "prescriptions"
    ? [{ bucket, id: Number(id) }]
    : collectDeleteTree(bucket, id);

    const linkedCount = tree.length - 1;

    const message = linkedCount
        ? "This will delete the selected " + schema[bucket].singular
          + " and " + linkedCount + " linked record(s).\n\n"
          + "This cannot be undone. Continue?"
        : "Delete this " + schema[bucket].singular
          + "? This cannot be undone.";

    if (getWorkspaceSettings().confirmDeletes !== false
            && !window.confirm(message)) return;

        if (bucket === "departments") {
        try {
            const response = await fetch(`/api/departments/${id}`, {
                method: "DELETE"
            });

            if (!response.ok) {
                throw new Error(await response.text() || "Department deletion failed.");
            }

            db.departments = db.departments.filter(
                item => Number(item.id) !== Number(id)
            );

            render();
            toast("Department deleted successfully.");
        } catch (error) {
            console.error(error);
            toast("Department delete failed: " + error.message);
        }
        return;
    }


    if (bucket === "patients") {
    try {
        const response = await fetch(`/api/patients/${id}`, {
            method: "DELETE"
        });

        if (!response.ok) {
            throw new Error(
                await response.text() || "Patient deletion failed."
            );
        }

        db.patients = db.patients.filter(
            item => Number(item.id) !== Number(id)
        );

        render();
        toast("Patient deleted successfully.");

    } catch (error) {
        console.error(error);
        toast("Patient delete failed: " + error.message);
    }

    return;
}



    // Delete doctors directly from Oracle
    if (bucket === "doctors") {
        try {
            const response = await fetch(`/api/doctors/${id}`, {
                method: "DELETE"
            });

            if (!response.ok) {
                throw new Error(
                    await response.text() || "Doctor deletion failed."
                );
            }

            db.doctors = db.doctors.filter(
                item => Number(item.id) !== Number(id)
            );

            render();
            toast("Doctor deleted successfully.");

        } catch (error) {
            console.error(error);
            toast("Doctor delete failed: " + error.message);
        }

        return;
    }



    // Delete appointments directly from Oracle
    if (bucket === "appointments") {
        try {
            const response = await fetch(`/api/appointments/${id}`, {
                method: "DELETE"
            });

            if (!response.ok) {
                throw new Error(
                    await response.text() || "Appointment deletion failed."
                );
            }

            db.appointments = db.appointments.filter(
                item => Number(item.id) !== Number(id)
            );

            render();
            toast("Appointment deleted successfully.");

        } catch (error) {
            console.error(error);
            toast("Appointment delete failed: " + error.message);
        }

        return;
    }


    // Delete prescriptions directly from Oracle
if (bucket === "prescriptions") {
    try {
        const response = await fetch(`/api/prescriptions/${id}`, {
            method: "DELETE"
        });

        if (!response.ok) {
            throw new Error(
                await response.text() || "Prescription deletion failed."
            );
        }

        db.prescriptions = db.prescriptions.filter(
            item => Number(item.id) !== Number(id)
        );

        render();
        toast("Prescription deleted successfully.");

    } catch (error) {
        console.error(error);
        toast("Prescription delete failed: " + error.message);
    }

    return;
}




// Delete prescription medicines directly from Oracle
if (bucket === "prescriptionMedicines") {
    const item = get(bucket, id);

    try {
        const response = await fetch(
            `/api/prescription-medicines/${item.prescriptionId}/${item.medicineId}`,
            { method: "DELETE" }
        );

        if (!response.ok) {
            throw new Error(
                await response.text() ||
                "Prescription medicine deletion failed."
            );
        }

        const refreshResponse = await fetch(
            "/api/prescription-medicines"
        );

        if (!refreshResponse.ok) {
            throw new Error("Could not refresh prescription medicines.");
        }

        const data = await refreshResponse.json();

        db.prescriptionMedicines = data.map((item, index) => ({
            id: index + 1,
            prescriptionId: item.prescriptionId,
            medicineId: item.medicineId,
            quantity: item.quantity,
            instructions: item.instructions || ""
        }));

        render();
        toast("Prescription medicine deleted successfully.");

    } catch (error) {
        console.error(error);
        toast("Delete failed: " + error.message);
    }

    return;
}



// Delete payments directly from Oracle
if (bucket === "payments") {
    try {
        const response = await fetch(`/api/payments/${id}`, {
            method: "DELETE"
        });

        if (!response.ok) {
            throw new Error(
                await response.text() || "Payment deletion failed."
            );
        }

        const refreshResponse = await fetch("/api/payments");

        if (!refreshResponse.ok) {
            throw new Error("Could not refresh payments.");
        }

        db.payments = (await refreshResponse.json()).map(item => ({
            id: item.paymentId,
            patientId: item.patientId,
            amount: item.amount,
            date: item.paymentDate,
            method: item.paymentMethod,
            status: item.paymentStatus
        }));

        render();
        toast("Payment deleted successfully.");

    } catch (error) {
        console.error(error);
        toast("Payment delete failed: " + error.message);
    }

    return;
}



// Delete medicines directly from Oracle
if (bucket === "medicines") {
    // Prevent deletion if the medicine is used in prescriptions
    const isUsed = db.prescriptionMedicines.some(
        item => Number(item.medicineId) === Number(id)
    );

    if (isUsed) {
        toast("Cannot delete this medicine because it is used in prescriptions.");
        return;
    }

    try {
        const response = await fetch(`/api/medicines/${id}`, {
            method: "DELETE"
        });

        if (!response.ok) {
            throw new Error(
                await response.text() || "Medicine deletion failed."
            );
        }

        const refreshResponse = await fetch("/api/medicines");

        if (!refreshResponse.ok) {
            throw new Error("Could not refresh medicines.");
        }

        const medicines = await refreshResponse.json();

        db.medicines = medicines.map(item => ({
            id: item.medicineId,
            name: item.medicineName,
            quantity: item.quantity,
            price: item.unitPrice,
            expiry: String(item.expiryDate).slice(0, 10)
        }));

        render();
        toast("Medicine deleted successfully.");

    } catch (error) {
        console.error(error);
        toast("Medicine delete failed: " + error.message);
    }

    return;
}



// Delete expenses directly from Oracle
if (bucket === "expenses") {
    try {
        const response = await fetch(`/api/expenses/${id}`, {
            method: "DELETE"
        });

        if (!response.ok) {
            throw new Error(
                await response.text() || "Expense deletion failed."
            );
        }

        const refreshResponse = await fetch("/api/expenses");

        if (!refreshResponse.ok) {
            throw new Error("Could not refresh expenses.");
        }

        const expenses = await refreshResponse.json();

        db.expenses = expenses.map(item => ({
            id: Number(item.expenseId),
            category: item.expenseCategory,
            description: item.description,
            amount: Number(item.amount),
            date: String(item.expenseDate).slice(0, 10),
            method: item.paymentMethod,
            status: item.paymentStatus,
            userId: Number(item.userId)
        }));

        render();
        toast("Expense deleted from Oracle successfully.");

    } catch (error) {
        console.error(error);
        toast("Expense delete failed: " + error.message);
    }

    return;
}


    toast("Unsupported record type.");
}

$("recordForm").addEventListener("submit", async event => {
    event.preventDefault();

    const key = editing?.key || currentPage;
    const config = schema[key];

    if (!config) return;
    const doctorStatusEdit = currentRole() === "Doctor"
        && key === "appointments" && editing !== null;
    if (!canManage(key) && !doctorStatusEdit) {
        toast("Your role cannot manage this record.");
        return;
    }
    const fields = doctorStatusEdit
        ? config.fields.filter(([name]) => name === "status")
        : config.fields;

    const formData = new FormData(event.target);
    const record = {};

    fields.forEach(([name, label, type]) => {
        let value = formData.get(name);

        if (type === "number" || type.startsWith("ref:")) {
            value = value === "" ? null : Number(value);
        }

        record[name] = value;
    });

    for (const [name, label, type, required] of fields) {
        if (required && (record[name] === null || record[name] === "")) {
            toast("Please complete " + label + ".");
            return;
        }

        if (type === "number" && Number(record[name]) < 0) {
            toast(label + " cannot be negative.");
            return;
        }
    }

    if (key === "appointments") {
        const appointment = doctorStatusEdit
            ? get("appointments", editing.id)
            : record;
        const message = appointmentDateRuleError(
            appointment.date, appointment.time, record.status
        );
        if (message) {
            toast(message);
            return;
        }
    }

    if (key === "doctors" &&
        !get("departments", record.departmentId)) {
        toast("Choose an existing department.");
        return;
    }

    if (!doctorStatusEdit && ["appointments", "prescriptions"].includes(key) &&
        (!get("patients", record.patientId) ||
         !get("doctors", record.doctorId))) {
        toast("Choose an existing patient and doctor.");
        return;
    }

    if (key === "prescriptionMedicines" &&
        (!get("prescriptions", record.prescriptionId) ||
         !get("medicines", record.medicineId))) {
        toast("Choose an existing prescription and medicine.");
        return;
    }

    if (key === "payments" && !get("patients", record.patientId)) {
        toast("Choose an existing patient.");
        return;
    }

    if (key === "expenses" && !get("users", record.userId)) {
        toast("Choose an existing staff user.");
        return;
    }



    // Save departments directly through Java API to Oracle
    if (key === "departments") {
        const isEditing = Boolean(editing);

        if (!isEditing) {
            record.id = Math.max(
                0,
                ...db.departments.map(item =>
                    Number(item.id) || 0
                )
            ) + 1;
        }

        try {
            await saveDepartmentToAPI(
                record,
                isEditing,
                editing?.id
            );

            const response = await fetch("/api/departments");

            if (!response.ok) {
                throw new Error("Could not refresh departments.");
            }

            db.departments = (await response.json()).map(item => ({
            id: item.DEPARTMENT_ID,
            name: item.DEPARTMENT_NAME,
            location: item.LOCATION
            }));

            closeForm();
            render();

            toast(isEditing
                ? "Department updated successfully."
                : "Department created successfully.");

        } catch (error) {
            console.error(error);
            toast("Department save failed: " + error.message);
        }

        return;
    }


    // Save patients directly through Java API to Oracle
if (key === "patients") {
    const isEditing = Boolean(editing);

    if (!isEditing) {
        record.id = Math.max(
            0,
            ...db.patients.map(item => Number(item.id) || 0)
        ) + 1;
    }

    try {
        await savePatientToAPI(
            record,
            isEditing,
            editing?.id
        );

        const response = await fetch("/api/patients");

        if (!response.ok) {
            throw new Error("Could not refresh patients.");
        }

        db.patients = (await response.json()).map(item => ({
            id: item.PATIENT_ID,
            name: item.FULL_NAME,
            gender: item.GENDER,
            dob: String(item.DATE_OF_BIRTH).slice(0, 10),
            phone: item.PHONE_NUMBER,
            address: item.ADDRESS,
            blood: item.BLOOD_GROUP
        }));

        closeForm();
        render();

        toast(isEditing
            ? "Patient updated successfully."
            : "Patient created successfully.");

    } catch (error) {
        console.error(error);
        toast("Patient save failed: " + error.message);
    }

    return;
}



// Save doctors directly through Java API to Oracle
if (key === "doctors") {
    const isEditing = Boolean(editing);

    if (!isEditing) {
        record.id = Math.max(
            0,
            ...db.doctors.map(item => Number(item.id) || 0)
        ) + 1;
    }

    try {
        await saveDoctorToAPI(
            record,
            isEditing,
            editing?.id
        );

        const response = await fetch("/api/doctors");

        if (!response.ok) {
            throw new Error("Could not refresh doctors.");
        }

        db.doctors = (await response.json()).map(item => ({
            id: item.doctorId,
            name: item.doctorName,
            specialty: item.specialization,
            phone: item.phoneNumber,
            email: item.email,
            departmentId: item.departmentId
        }));

        closeForm();
        render();

        toast(isEditing
            ? "Doctor updated successfully."
            : "Doctor created successfully.");

    } catch (error) {
        console.error(error);
        toast("Doctor save failed: " + error.message);
    }

    return;
}



// Save appointments directly through Java API to Oracle
if (key === "appointments") {
    const isEditing = Boolean(editing);

    if (!isEditing) {
        record.id = Math.max(
            0,
            ...db.appointments.map(item => Number(item.id) || 0)
        ) + 1;
    }

    try {
        await saveAppointmentToAPI(
            record,
            isEditing,
            editing?.id
        );

        const response = await fetch("/api/appointments");

        if (!response.ok) {
            throw new Error("Could not refresh appointments.");
        }

        db.appointments = (await response.json()).map(item => ({
            id: item.appointmentId,
            patientId: item.patientId,
            doctorId: item.doctorId,
            date: item.appointmentDate,
            time: item.appointmentTime,
            status: item.status
        }));

        closeForm();
        render();

        toast(isEditing
            ? "Appointment updated successfully."
            : "Appointment created successfully.");

    } catch (error) {
        console.error(error);
        toast("Appointment save failed: " + error.message);
    }

    return;
}


// Save prescriptions directly through Java API to Oracle
if (key === "prescriptions") {
    const isEditing = Boolean(editing);

    if (!isEditing) {
        record.id = Math.max(
            0,
            ...db.prescriptions.map(item => Number(item.id) || 0)
        ) + 1;
    }

    try {
        await savePrescriptionToAPI(
            record,
            isEditing,
            editing?.id
        );

        const response = await fetch("/api/prescriptions");

        if (!response.ok) {
            throw new Error("Could not refresh prescriptions.");
        }

        db.prescriptions = (await response.json()).map(item => ({
            id: item.prescriptionId,
            patientId: item.patientId,
            doctorId: item.doctorId,
            date: String(item.prescriptionDate).slice(0, 10)
        }));

        closeForm();
        render();

        toast(isEditing
            ? "Prescription updated successfully."
            : "Prescription created successfully.");

    } catch (error) {
        console.error(error);
        toast("Prescription save failed: " + error.message);
    }

    return;
}



// Save medicines directly through Java API to Oracle
if (key === "medicines") {
    const isEditing = Boolean(editing);

    if (!isEditing) {
        record.id = Math.max(
            0,
            ...db.medicines.map(item => Number(item.id) || 0)
        ) + 1;
    }

    try {
        await saveMedicineToAPI(
            record,
            isEditing,
            editing?.id
        );

        const response = await fetch("/api/medicines");

        if (!response.ok) {
            throw new Error("Could not refresh medicines.");
        }

        db.medicines = (await response.json()).map(item => ({
            id: item.medicineId,
            name: item.medicineName,
            quantity: item.quantity,
            price: item.unitPrice,
            expiry: String(item.expiryDate).slice(0, 10)
        }));

        closeForm();
        render();

        toast(isEditing
            ? "Medicine updated successfully."
            : "Medicine created successfully.");

    } catch (error) {
        console.error(error);
        toast("Medicine save failed: " + error.message);
    }

    return;
}



// Save prescription medicines directly through Oracle
if (key === "prescriptionMedicines") {
    const isEditing = Boolean(editing);

    const existingRecord = isEditing
        ? get(key, editing.id)
        : null;

    try {
        await savePrescriptionMedicineToAPI(
            record,
            isEditing,
            existingRecord
        );

        const response = await fetch(
            "/api/prescription-medicines"
        );

        if (!response.ok) {
            throw new Error(
                "Could not refresh prescription medicines."
            );
        }

        const data = await response.json();

        db.prescriptionMedicines = data.map((item, index) => ({
            id: index + 1,
            prescriptionId: item.prescriptionId,
            medicineId: item.medicineId,
            quantity: item.quantity,
            instructions: item.instructions || ""
        }));

        closeForm();
        render();

        toast(isEditing
            ? "Prescription medicine updated successfully."
            : "Prescription medicine created successfully.");

    } catch (error) {
        console.error(error);
        toast("Prescription medicine save failed: " + error.message);
    }

    return;
}



// Save payments directly through Java API to Oracle
if (key === "payments") {
    const isEditing = Boolean(editing);

    if (!isEditing) {
        record.id = Math.max(
            0,
            ...db.payments.map(item => Number(item.id) || 0)
        ) + 1;
    }

    try {
        await savePaymentToAPI(
            record,
            isEditing,
            editing?.id
        );

        const response = await fetch("/api/payments");

        if (!response.ok) {
            throw new Error("Could not refresh payments.");
        }

        db.payments = (await response.json()).map(item => ({
            id: item.paymentId,
            patientId: item.patientId,
            amount: item.amount,
            date: item.paymentDate,
            method: item.paymentMethod,
            status: item.paymentStatus
        }));

        closeForm();
        render();

        toast(isEditing
            ? "Payment updated successfully."
            : "Payment created successfully.");

    } catch (error) {
        console.error(error);
        toast("Payment save failed: " + error.message);
    }

    return;
}



// Save expenses directly to Oracle
if (key === "expenses") {
    const isEditing = Boolean(editing);

    if (!isEditing) {
        record.id = Math.max(
            8000,
            ...db.expenses.map(item => Number(item.id) || 0)
        ) + 1;
    }

    try {
        await saveExpenseToAPI(record, isEditing, editing?.id);

        const response = await fetch("/api/expenses");

        if (!response.ok) {
            throw new Error("Could not refresh expenses.");
        }

        db.expenses = (await response.json()).map(item => ({
            id: Number(item.expenseId),
            category: item.expenseCategory,
            description: item.description,
            amount: Number(item.amount),
            date: String(item.expenseDate).slice(0, 10),
            method: item.paymentMethod,
            status: item.paymentStatus,
            userId: Number(item.userId)
        }));

        closeForm();
        render();
        toast(isEditing
            ? "Expense updated successfully."
            : "Expense created successfully.");

    } catch (error) {
        console.error(error);
        toast("Expense save failed: " + error.message);
    }

    return;
}


// Save users directly to Oracle
if (key === "users") {
    const isEditing = Boolean(editing);

    if (!isEditing) {
        record.id = Math.max(
            3000,
            ...db.users.map(item => Number(item.id) || 0)
        ) + 1;
    }

    try {
        await saveUserToAPI(record, isEditing, editing?.id);

        const response = await fetch("/api/users");

        if (!response.ok) {
            throw new Error("Could not refresh users.");
        }

       db.users = (await response.json()).map(item => ({
            id: Number(item.userId),
            username: item.username,
            role: item.role,
            doctorId: item.doctorId
        }));

        closeForm();
        render();
        toast(isEditing
            ? "User updated successfully."
            : "User created successfully.");

    } catch (error) {
        console.error(error);
        toast("User save failed: " + error.message);
    }

    return;
}



    toast("Unsupported record type.");
});

$("modal").addEventListener("click", event => {
    if (event.target === $("modal")) closeForm();
});


/* =========================================================
   Popal Authentication
   Browser-only demo authentication; production requires a
   trusted server, database, HTTPS and server-side sessions.
   ========================================================= */

/* =========================================================
   Popal Authentication
   Oracle-based staff login
   ========================================================= */


/* =========================================================
   Popal Authentication
   Oracle-based staff login and registration
   ========================================================= */

const authSessionKey = "novax_auth_session_v1";

function showAuthMessage(message, type = "error") {
    const box = $("authMessage");
    box.textContent = message;
    box.className = "auth-message " + type;
}

// Switch between Sign In and Create Account
function setAuthMode(mode = "login") {
    const isLogin = mode === "login";

    $("loginForm").hidden = !isLogin;
   if ($("registerForm")) {
        $("registerForm").hidden = isLogin;
    }

    $("loginTab").classList.toggle("active", isLogin);
    if ($("registerTab")) {
        $("registerTab").classList.toggle("active", !isLogin);
    }

    $("authTitle").textContent =
        isLogin ? "Welcome back" : "Create your account";

    $("authSubtitle").textContent = isLogin
        ? "Sign in to continue to your hospital workspace."
        : "Register your staff account to access Popal.";

    showAuthMessage("");
}


async function startAuthenticatedSession(user) {
    sessionStorage.setItem(authSessionKey, JSON.stringify(user));

    $("authScreen").classList.add("auth-hidden");
    $("mainApp").classList.remove("app-locked");

    updateUserAvatar(user);
    populateProfile(user);
    applyRolePermissions();

    if (!window.novaxAppInitialized) {
        buildPages();
        window.novaxAppInitialized = true;
        applyRolePermissions();
    }
    await loadData();
    applyRolePermissions();
    render();
    go("dashboard");
}


function getCurrentAuthUser() {
    try {
        return JSON.parse(
            sessionStorage.getItem(authSessionKey) || "null"
        );
    } catch (error) {
        return null;
    }
}

let activeProfileUserId = null;
let savedProfileData = null;
let pendingProfilePhoto = null;
let profilePhotoReadId = 0;
let profilePhotoLoading = false;

function profileDataStorageKey(userId) {
    return `novax_profile_data_${userId}`;
}

function profilePhotoStorageKey(userId) {
    return `novax_profile_photo_${userId}`;
}

function readProfileData(user) {
    const fallback = {
        fullName: user?.fullName || user?.username || "Staff member",
        email: "",
        phone: "",
        photo: null
    };
    if (!user || user.userId == null) return fallback;

    try {
        const savedProfile = localStorage.getItem(profileDataStorageKey(user.userId));
        const legacyPhoto = localStorage.getItem(profilePhotoStorageKey(user.userId));
        if (savedProfile === null) {
            return { ...fallback, photo: legacyPhoto };
        }

        const data = JSON.parse(savedProfile);
        if (!data || typeof data !== "object" || Array.isArray(data)) {
            throw new Error("Saved profile data has an invalid format.");
        }

        return {
            fullName: typeof data.fullName === "string" && data.fullName.trim()
                ? data.fullName.trim()
                : fallback.fullName,
            email: typeof data.email === "string" ? data.email : "",
            phone: typeof data.phone === "string" ? data.phone : "",
            photo: Object.prototype.hasOwnProperty.call(data, "photo")
                ? data.photo
                : legacyPhoto
        };
    } catch (error) {
        console.error("Could not read saved profile details:", error);
        toast("Could not load saved profile details.");
        return fallback;
    }
}

function updateUserAvatar(user) {
    const profileButton = $("userAvatar");
    const avatarMark = $("userAvatarMark");
    if (!profileButton || !avatarMark || !user) return;

    const profileData = readProfileData(user);
    const displayName = profileData.fullName || user.username || "Staff member";
    const displayRole = user.role || "Staff";
    const photo = profileData.photo;
    avatarMark.replaceChildren();
    avatarMark.classList.toggle("has-photo", Boolean(photo));

    if (photo) {
        const image = document.createElement("img");
        image.src = photo;
        image.alt = "";
        avatarMark.appendChild(image);
    } else {
        avatarMark.textContent = initials(displayName);
    }

    $("userDisplayName").textContent = displayName;
    $("userDisplayRole").textContent = displayRole;
    profileButton.title = displayName + " · " + displayRole;
    profileButton.setAttribute(
        "aria-label",
        "Open profile for " + displayName + ", " + displayRole
    );
}

function populateProfile(user) {
    if (!user) return;

    profilePhotoReadId += 1;
    profilePhotoLoading = false;
    activeProfileUserId = String(user.userId);
    savedProfileData = readProfileData(user);
    pendingProfilePhoto = savedProfileData.photo;
    const displayName = savedProfileData.fullName || user.username || "Staff member";
    $("profileName").value = displayName;
    $("profilePhone").value = savedProfileData.phone;
    $("profileEmail").value = savedProfileData.email;
    $("profileHeroName").textContent = displayName;
    $("profileHeroRole").textContent = user.role || "Staff";

    $("profileAccountType").textContent = "Staff account";
    $("profileUsername").textContent = user.username || "—";
    $("profileAccountId").textContent = String(user.userId || "—");

    renderProfilePhoto(savedProfileData.photo, displayName);
    renderProfilePhoto(savedProfileData.photo, displayName, $("profilePhotoDraftPreview"));
    $("profilePhotoInput").value = "";
    updateProfileDraftState();
}

function renderProfilePhoto(photo, name, preview = $("profilePhotoPreview")) {
    if (!preview) return;

    preview.replaceChildren();

    if (photo) {
        const image = document.createElement("img");
        image.src = photo;
        image.alt = "Profile picture";
        preview.appendChild(image);
    } else {
        preview.textContent = initials(name || "NX");
    }
}

function updateProfileDraftState() {
    if (!savedProfileData) return;

    const changed = $("profileName").value.trim() !== savedProfileData.fullName
        || $("profilePhone").value.trim() !== savedProfileData.phone
        || $("profileEmail").value.trim() !== savedProfileData.email
        || pendingProfilePhoto !== savedProfileData.photo;
    $("profileSaveButton").disabled = !changed || profilePhotoLoading;
    $("profileDiscardButton").disabled = !changed && !profilePhotoLoading;
    $("profileSaveMessage").textContent = profilePhotoLoading
        ? "Preparing your photo…"
        : changed
            ? "Unsaved changes — save to apply them."
            : "Your profile is up to date.";
}

function endAuthenticatedSession() {
    profilePhotoReadId += 1;
    profilePhotoLoading = false;
    activeProfileUserId = null;
    savedProfileData = null;
    pendingProfilePhoto = null;
    sessionStorage.removeItem(authSessionKey);
    fetch("/api/auth/logout", { method: "POST" }).catch(error => {
        console.error("Server logout failed:", error);
    });
    Object.keys(db).forEach(key => { db[key] = []; });

    $("mainApp").classList.add("app-locked");
    $("authScreen").classList.remove("auth-hidden");

    $("loginForm").reset();
    $("registerForm").reset();

    setAuthMode("login");
}

$("userAvatar").addEventListener("click", () => go("profile"));

$("profileForm").addEventListener("input", () => {
    renderProfilePhoto(
        pendingProfilePhoto,
        $("profileName").value.trim() || savedProfileData?.fullName,
        $("profilePhotoDraftPreview")
    );
    updateProfileDraftState();
});

$("profileForm").addEventListener("submit", event => {
    event.preventDefault();

    const user = getCurrentAuthUser();
    if (!user || !savedProfileData || String(user.userId) !== activeProfileUserId) {
        toast("Sign in again before saving profile changes.");
        return;
    }

    if (profilePhotoLoading) return;

    const profileData = {
        fullName: $("profileName").value.trim(),
        phone: $("profilePhone").value.trim(),
        email: $("profileEmail").value.trim(),
        photo: pendingProfilePhoto
    };
    if (!profileData.fullName) {
        $("profileName").reportValidity();
        return;
    }

    try {
        localStorage.setItem(profileDataStorageKey(user.userId), JSON.stringify(profileData));
    } catch (error) {
        console.error("Could not save profile details:", error);
        $("profileSaveMessage").textContent = "Could not save your profile. Try a smaller photo.";
        toast("Could not save your profile changes.");
        return;
    }

    savedProfileData = profileData;
    pendingProfilePhoto = profileData.photo;
    $("profileName").value = profileData.fullName;
    $("profileHeroName").textContent = profileData.fullName;
    renderProfilePhoto(profileData.photo, profileData.fullName);
    renderProfilePhoto(profileData.photo, profileData.fullName, $("profilePhotoDraftPreview"));
    updateUserAvatar(user);
    updateProfileDraftState();
    $("profileSaveMessage").textContent = "Profile changes saved in this browser.";
});

$("profileDiscardButton").addEventListener("click", () => {
    if (!savedProfileData) return;

    profilePhotoReadId += 1;
    profilePhotoLoading = false;
    pendingProfilePhoto = savedProfileData.photo;
    $("profileName").value = savedProfileData.fullName;
    $("profilePhone").value = savedProfileData.phone;
    $("profileEmail").value = savedProfileData.email;
    $("profilePhotoInput").value = "";
    renderProfilePhoto(savedProfileData.photo, savedProfileData.fullName, $("profilePhotoDraftPreview"));
    updateProfileDraftState();
});

$("removeProfilePhoto").addEventListener("click", () => {
    if (!savedProfileData) return;

    profilePhotoReadId += 1;
    profilePhotoLoading = false;
    pendingProfilePhoto = null;
    $("profilePhotoInput").value = "";
    renderProfilePhoto(null, $("profileName").value.trim() || savedProfileData.fullName, $("profilePhotoDraftPreview"));
    updateProfileDraftState();
});

$("profilePhotoInput").addEventListener("change", event => {
    const file = event.target.files[0];
    event.target.value = "";
    if (!file) return;

    const readId = ++profilePhotoReadId;
    profilePhotoLoading = false;
    if (!["image/png", "image/jpeg", "image/webp"].includes(file.type)) {
        updateProfileDraftState();
        toast("Please choose a JPG, PNG or WEBP image.");
        return;
    }
    if (file.size > 5 * 1024 * 1024) {
        updateProfileDraftState();
        toast("Image must be 5 MB or smaller.");
        return;
    }

    profilePhotoLoading = true;
    updateProfileDraftState();
    const reader = new FileReader();
    reader.onload = () => {
        if (readId !== profilePhotoReadId) return;
        if (typeof reader.result !== "string") {
            profilePhotoLoading = false;
            updateProfileDraftState();
            toast("Could not read the selected image.");
            return;
        }

        const sourceImage = new Image();
        sourceImage.onload = () => {
            if (readId !== profilePhotoReadId) return;
            const maxSide = 512;
            const scale = Math.min(1, maxSide / Math.max(sourceImage.width, sourceImage.height));
            const canvas = document.createElement("canvas");
            canvas.width = Math.max(1, Math.round(sourceImage.width * scale));
            canvas.height = Math.max(1, Math.round(sourceImage.height * scale));
            const context = canvas.getContext("2d");
            if (!context) {
                profilePhotoLoading = false;
                updateProfileDraftState();
                toast("Could not prepare the selected photo.");
                return;
            }
            try {
                context.drawImage(sourceImage, 0, 0, canvas.width, canvas.height);
                pendingProfilePhoto = canvas.toDataURL("image/jpeg", 0.82);
            } catch (error) {
                console.error("Could not prepare the selected photo:", error);
                profilePhotoLoading = false;
                updateProfileDraftState();
                toast("Could not prepare the selected photo.");
                return;
            }
            profilePhotoLoading = false;
            renderProfilePhoto(
                pendingProfilePhoto,
                $("profileName").value.trim() || savedProfileData?.fullName,
                $("profilePhotoDraftPreview")
            );
            updateProfileDraftState();
        };
        sourceImage.onerror = () => {
            if (readId !== profilePhotoReadId) return;
            profilePhotoLoading = false;
            updateProfileDraftState();
            toast("The selected image could not be opened.");
        };
        sourceImage.src = reader.result;
    };
    reader.onerror = () => {
        if (readId !== profilePhotoReadId) return;
        profilePhotoLoading = false;
        updateProfileDraftState();
        toast("Could not read the selected image.");
    };
    reader.readAsDataURL(file);
});

// Authentication tabs
$("loginTab").addEventListener("click", () => setAuthMode("login"));
if ($("registerTab")) {
    $("registerTab").addEventListener("click", () => setAuthMode("register"));
}

// Links below the forms
document.querySelectorAll("[data-switch-auth]").forEach(button => {
    button.hidden = button.dataset.switchAuth === "register";

    button.addEventListener("click", () => {
        setAuthMode(button.dataset.switchAuth);
    });
});
if ($("registerTab")) $("registerTab").hidden = true;

// Show/hide password buttons
document.querySelectorAll("[data-toggle-password]").forEach(button => {
    button.addEventListener("click", () => {
        const input = $(button.dataset.togglePassword);

        input.type =
            input.type === "password" ? "text" : "password";

        button.setAttribute(
            "aria-label",
            input.type === "password" ? "Show password" : "Hide password"
        );
    });
});

// =========================
// ORACLE STAFF REGISTRATION
// =========================

if ($("registerForm")) {
    $("registerForm").addEventListener("submit", async event => {
    event.preventDefault();

    const username = $("registerUsername").value.trim();
    const password = $("registerPassword").value;
    const confirmPassword = $("registerConfirm").value;

    if (password !== confirmPassword) {
        showAuthMessage("Passwords do not match.");
        return;
    }

    const submit = event.submitter;

    if (submit) {
        submit.disabled = true;
        submit.classList.add("is-loading");
    }

    try {
        const response = await fetch("/api/auth/register", {
            method: "POST",
            headers: {
                "Content-Type": "application/json"
            },
            body: JSON.stringify({
                username,
                password,
                confirmPassword
            })
        });

        const result = await response.json();

        if (!response.ok) {
            throw new Error(
                result.detail || result.message ||
                "Registration failed."
            );
        }

        // Automatically sign in the newly registered staff member.
        await startAuthenticatedSession(result);

        event.target.reset();

        toast("Welcome to Popal, " + result.username + "!");

    } catch (error) {
        showAuthMessage(
            error.message || "Could not connect to the hospital server."
        );
    } finally {
        if (submit) {
            submit.disabled = false;
            submit.classList.remove("is-loading");
        }
    }

    });
}

// =========================
// ORACLE STAFF LOGIN
// =========================

$("loginForm").addEventListener("submit", async event => {
    event.preventDefault();

    const role = $("loginRole").value;
    const username = $("loginUsername").value.trim();
    const password = $("loginPassword").value;

    const submit = event.submitter;

    if (submit) {
        submit.disabled = true;
        submit.classList.add("is-loading");
    }

    try {
        const response = await fetch("/api/auth/login", {
            method: "POST",
            headers: {
                "Content-Type": "application/json"
            },
            body: JSON.stringify({
                role,
                username,
                password
            })
        });

        const result = await response.json();

        if (!response.ok) {
            const errorMessage = response.status === 401
                ? "Invalid username or password."
                : response.status >= 500
                    ? "Sign-in failed because of a server or database error. Please contact the administrator."
                    : result.detail || result.message ||
                        `Sign-in failed (${response.status}).`;
            throw new Error(errorMessage);
        }

        if (result.role !== role) {
            await fetch("/api/auth/logout", { method: "POST" });
            throw new Error("The selected role does not match this account.");
        }

        await startAuthenticatedSession(result);

        event.target.reset();

        toast("Welcome, " + result.username + "!");

    } catch (error) {
        showAuthMessage(
            error.message || "Could not connect to the hospital server."
        );
    } finally {
        if (submit) {
            submit.disabled = false;
            submit.classList.remove("is-loading");
        }
    }
});

// Logout
function signOut() {
    endAuthenticatedSession();
    toast("You have been signed out.");
}
$("sidebarLogoutButton")?.addEventListener("click", signOut);
$("profileSignOutButton")?.addEventListener("click", signOut);

// Restore an existing browser session
async function restoreAuthSession() {
    try {
        const response = await fetch("/api/auth/session");
        if (response.ok) {
            await startAuthenticatedSession(await response.json());
            return true;
        }
        if (response.status !== 401) {
            throw new Error("Could not verify the current sign-in.");
        }
    } catch (error) {
        console.error("Session restore failed:", error);
        showAuthMessage(error.message || "Could not verify the current sign-in.");
    }

    sessionStorage.removeItem(authSessionKey);
    $("mainApp").classList.add("app-locked");
    $("authScreen").classList.remove("auth-hidden");

    return false;
}

restoreAuthSession();
setAuthMode("login");
