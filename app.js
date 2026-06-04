/* ==========================================================================
   ROOMIFY APPLICATION CORE ENGINE & STATE MANAGEMENT (SINGLE PORTAL)
   ========================================================================== */

// Initial App State Schema
const DEFAULT_STATE = {
    pendingRequests: [
        {
            id: 'req_default_priya',
            fullname: 'Priya Patel',
            mobile: '9876543219',
            fatherMobile: '9765432109',
            aadhar: '4532-1098-7654',
            email: 'priya.patel@email.com',
            address: 'Row House #4, Cyber Vista Layout, Pune',
            deposit: 6000,
            joindate: '2026-06',
            status: 'pending',
            timestamp: new Date().toLocaleString()
        }
    ],
    activeMembers: [
        {
            id: 'mem_default_aarav',
            fullname: 'Aarav Sharma',
            mobile: '8877665544',
            fatherMobile: '9888777666',
            aadhar: '9988-7766-5544',
            email: 'aarav.sharma@email.com',
            address: 'Flat 204, Green Heights Residency, Mumbai',
            deposit: 8000,
            joindate: '2026-04',
            status: 'approved',
            username: 'aarav_s',
            password: 'Password123',
            profilePic: 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=100&auto=format&fit=crop&q=60&ixlib=rb-4.0.3',
            roomNumber: 'Room 204',
            rentHistory: [
                { month: 'April 2026', amount: 5000, date: '2026-04-05', txId: 'TXN87654321', status: 'Paid' },
                { month: 'May 2026', amount: 5000, date: '2026-05-02', txId: 'TXN98765432', status: 'Paid' }
            ],
            billHistory: [
                { month: 'April 2026', amount: 350, date: '2026-04-12', txId: 'TXNE876543', status: 'Paid' }
            ],
            timestamp: new Date().toLocaleString()
        }
    ],
    sessionMember: null,
    sessionAdmin: false,
    notifications: [
        {
            id: 'notif_default',
            title: 'System Initialized',
            body: 'Welcome to Roomify Administrative Console!',
            timestamp: new Date().toLocaleString(),
            read: false,
            type: 'system'
        }
    ],
    bills: []
};

// State Object Loaded from LocalStorage or Default State
let state = JSON.parse(localStorage.getItem('roomify_state'));
if (!state || !state.pendingRequests.some(r => r.id === 'req_default_priya' && r.fatherMobile)) {
    state = DEFAULT_STATE;
    localStorage.setItem('roomify_state', JSON.stringify(state));
}

// Safety recovery initialization for older states
if (!state.notifications) {
    state.notifications = [
        {
            id: 'notif_default',
            title: 'System Initialized',
            body: 'Welcome to Roomify Administrative Console!',
            timestamp: new Date().toLocaleString(),
            read: false,
            type: 'system'
        }
    ];
}
if (!state.bills) {
    state.bills = [];
}

// Temporary holder for multi-page signup details
let tempSignupDetails = {};
let tempBillAttachName = '';
let tempBillAttachData = '';

// Device Navigation Stack for Unified App
let appNavStack = ['login'];

// Current Active Admin Tab ('pending' or 'members')
let currentAdminTab = 'pending';

// Save current state helper
function saveState() {
    localStorage.setItem('roomify_state', JSON.stringify(state));
}

/* ==========================================================================
   INITIALIZATION & APP LIFE CYCLE
   ========================================================================== */

window.addEventListener('DOMContentLoaded', () => {
    // Dynamic Simulator Clock Engine
    setInterval(updateSimulatedClock, 1000);
    updateSimulatedClock();
    
    // Initialize OS-Level Automatic Theme Engine
    setupAutomaticThemeEngine();
    
    // Aadhar Input Auto-Formatter Hook
    setupAadharFormatter();
    
    // Input Restrictions (Mobile limit & digit filters)
    setupInputRestrictions();
    
    // Initial Render
    renderAdminDashboard();
    updateBellBadge();
    renderNotifications();
    
    // Smooth App Opening Animation Sequence (Splash Screen Delay)
    setTimeout(() => {
        const splashEl = document.getElementById('app-view-splash');
        if (splashEl) {
            splashEl.classList.add('fade-exit');
            
            setTimeout(() => {
                splashEl.classList.remove('active');
                
                // Determine initial view after opening sequence completes
                let initialView = 'login';
                if (state.sessionAdmin) {
                    initialView = 'admin';
                    appNavStack = ['admin'];
                    renderAdminDashboard();
                } else if (state.sessionMember) {
                    initialView = 'dashboard';
                    appNavStack = ['dashboard'];
                    renderMemberDashboard();
                } else {
                    appNavStack = ['login'];
                }
                
                switchViewDirectly(initialView);
                showToast('🚀 Welcome to Roomify', 'Unified portal is ready.', '✨');
            }, 600);
        }
    }, 2500);
});

// Update the Status Bar Clock
function updateSimulatedClock() {
    const now = new Date();
    let hours = now.getHours();
    let minutes = now.getMinutes();
    const ampm = hours >= 12 ? 'PM' : 'AM';
    hours = hours % 12;
    hours = hours ? hours : 12; // the hour '0' should be '12'
    minutes = minutes < 10 ? '0' + minutes : minutes;
    const timeStr = hours + ':' + minutes + ' ' + ampm;
    
    const timeEl = document.querySelector('.status-time');
    if (timeEl) {
        timeEl.textContent = timeStr;
    }
}

/* ==========================================================================
   OS-LEVEL AUTOMATIC THEME ENGINE (DARK & LIGHT MODE ADAPTATION)
   ========================================================================== */

function setupAutomaticThemeEngine() {
    const mediaQuery = window.matchMedia('(prefers-color-scheme: dark)');
    
    const applyTheme = (isDark) => {
        if (isDark) {
            document.body.classList.remove('light-mode');
        } else {
            document.body.classList.add('light-mode');
        }
    };
    
    // Initial apply
    applyTheme(mediaQuery.matches);
    
    // Listener for live OS adjustments
    mediaQuery.addEventListener('change', (e) => {
        applyTheme(e.matches);
        showToast('System Theme', e.matches ? 'Synchronized with OS Dark Mode.' : 'Synchronized with OS Light Mode.', '🎨');
    });
}

/* ==========================================================================
   NOTIFICATION CENTER ENGINE
   ========================================================================== */

function dispatchNotification(title, body, type = 'system') {
    if (!state.notifications) state.notifications = [];
    const notif = {
        id: 'notif_' + Date.now() + '_' + Math.floor(Math.random() * 1000),
        title: title,
        body: body,
        timestamp: new Date().toLocaleString(),
        read: false,
        type: type
    };
    state.notifications.unshift(notif);
    saveState();
    renderNotifications();
    updateBellBadge();
}

function toggleNotificationCenter() {
    const panel = document.getElementById('notification-dropdown-panel');
    panel.classList.toggle('hidden');
    if (!panel.classList.contains('hidden')) {
        // Mark all as read when opening notification panel
        state.notifications.forEach(n => n.read = true);
        saveState();
        updateBellBadge();
        renderNotifications();
    }
}

function clearAllNotifications() {
    state.notifications = [];
    saveState();
    updateBellBadge();
    renderNotifications();
}

function updateBellBadge() {
    const badge = document.getElementById('bell-badge-count');
    if (!badge) return;
    const unreadCount = state.notifications.filter(n => !n.read).length;
    if (unreadCount > 0) {
        badge.textContent = unreadCount;
        badge.classList.remove('hidden');
    } else {
        badge.classList.add('hidden');
    }
}

function renderNotifications() {
    const container = document.getElementById('notif-list-container');
    if (!container) return;
    container.innerHTML = '';
    
    if (state.notifications.length === 0) {
        container.innerHTML = `
            <div class="notif-empty">
                <span class="notif-empty-icon">🔔</span>
                <p>No notifications yet</p>
            </div>
        `;
        return;
    }
    
    state.notifications.forEach(notif => {
        let typeIcon = '🔔';
        if (notif.type === 'request') typeIcon = '📂';
        else if (notif.type === 'bill') typeIcon = '⚡';
        else if (notif.type === 'status') typeIcon = '🟢';
        else if (notif.type === 'deactivate') typeIcon = '🔴';
        
        const notifItem = document.createElement('div');
        notifItem.className = `notif-item ${notif.read ? '' : 'unread'}`;
        notifItem.innerHTML = `
            <div class="notif-icon">${typeIcon}</div>
            <div class="notif-content">
                <div class="notif-title">${notif.title}</div>
                <div class="notif-body">${notif.body}</div>
                <div class="notif-time">${notif.timestamp}</div>
            </div>
        `;
        container.appendChild(notifItem);
    });
}

/* ==========================================================================
   NOTIFICATIONS / TOAST SYSTEM
   ========================================================================== */

function showToast(title, message, icon = '🔔') {
    const container = document.getElementById('toast-container');
    const toast = document.createElement('div');
    toast.className = 'toast';
    
    toast.innerHTML = `
        <div class="toast-icon">${icon}</div>
        <div class="toast-body">
            <div class="toast-title">${title}</div>
            <div class="toast-msg">${message}</div>
        </div>
    `;
    
    container.appendChild(toast);
    
    // Auto-remove after 4 seconds
    setTimeout(() => {
        toast.classList.add('removing');
        toast.addEventListener('animationend', () => {
            toast.remove();
        });
    }, 4000);
}

/* ==========================================================================
   NAVIGATION ENGINE (SCREEN SWITCHES)
   ========================================================================== */

function switchAppView(viewId) {
    if (appNavStack[appNavStack.length - 1] !== viewId) {
        appNavStack.push(viewId);
    }
    switchViewDirectly(viewId);
}

function switchViewDirectly(viewId) {
    const screens = document.querySelectorAll('#appScreen .screen-view');
    screens.forEach(screen => {
        screen.classList.remove('active');
    });
    
    const targetScreen = document.getElementById(`app-view-${viewId}`);
    if (targetScreen) {
        targetScreen.classList.add('active');
    }
}

// Android Hardware Back button handler
function goBackAndroid() {
    if (appNavStack.length > 1) {
        appNavStack.pop();
        const prevView = appNavStack[appNavStack.length - 1];
        switchViewDirectly(prevView);
    } else {
        showToast('Navigation Alert', 'Already on the entrance gate.', '📱');
    }
}

// Android Hardware Home button handler
function goHomeAndroid() {
    appNavStack = ['login'];
    handleLogoutSilently();
    switchViewDirectly('login');
    showToast('Device Home', 'Returned to Entrance Portal.', '🏠');
}

// Android Hardware Recents button handler
function goRecentsAndroid() {
    showToast('Simulator Settings', 'System multitasking menu is simulated.', '📱');
}

/* ==========================================================================
   AADHAR AUTO-FORMATTER LOGIC
   ========================================================================== */

function setupAadharFormatter() {
    const aadharInput = document.getElementById('member-aadhar');
    if (!aadharInput) return;
    
    aadharInput.addEventListener('input', (e) => {
        let val = e.target.value.replace(/\D/g, ''); // remove all non-digits
        if (val.length > 12) val = val.substring(0, 12);
        
        let formatted = '';
        if (val.length > 0) {
            formatted += val.substring(0, 4);
        }
        if (val.length > 4) {
            formatted += '-' + val.substring(4, 8);
        }
        if (val.length > 8) {
            formatted += '-' + val.substring(8, 12);
        }
        
        e.target.value = formatted;
    });
}

/* Custom Input Restrictions Engine (Enforces 10-digit limit and digit-only characters) */
function setupInputRestrictions() {
    const restrictTo10Digits = (elementId) => {
        const input = document.getElementById(elementId);
        if (!input) return;
        input.addEventListener('input', (e) => {
            let val = e.target.value.replace(/\D/g, ''); // remove non-digits
            if (val.length > 10) val = val.substring(0, 10);
            e.target.value = val;
        });
    };
    const restrictToAlphabets = (elementId) => {
        const input = document.getElementById(elementId);
        if (!input) return;
        input.addEventListener('input', (e) => {
            let val = e.target.value.replace(/[^a-zA-Z\s]/g, ''); // remove non-alphabets and non-spaces
            e.target.value = val;
        });
    };
    restrictTo10Digits('member-mobile');
    restrictTo10Digits('member-father-mobile');
    restrictToAlphabets('member-fullname');
}

/* Password Toggle Visibility Utility */
function togglePasswordVisibility(inputId, btnEl) {
    const input = document.getElementById(inputId);
    if (!input) return;
    
    const eyeIcon = btnEl.querySelector('.eye-icon');
    const eyeOffIcon = btnEl.querySelector('.eye-off-icon');
    
    if (input.type === 'password') {
        input.type = 'text';
        eyeIcon.classList.add('hidden');
        eyeOffIcon.classList.remove('hidden');
    } else {
        input.type = 'password';
        eyeIcon.classList.remove('hidden');
        eyeOffIcon.classList.add('hidden');
    }
}

/* Aadhaar Card Document Upload Logic */
function handleAadharDocUpload(event) {
    const file = event.target.files[0];
    if (!file) return;
    
    // Check file size (2MB limit)
    if (file.size > 2 * 1024 * 1024) {
        showToast('Size Error', 'File size exceeds 2MB limit.', '⚠️');
        event.target.value = '';
        return;
    }
    
    const zone = document.getElementById('aadhar-upload-zone');
    const statusText = document.getElementById('upload-status-text');
    const docNameInput = document.getElementById('member-aadhar-doc-name');
    const docDataInput = document.getElementById('member-aadhar-doc-data');
    
    const reader = new FileReader();
    reader.onload = function(e) {
        docNameInput.value = file.name;
        docDataInput.value = e.target.result;
        
        statusText.textContent = 'Attached: ' + file.name;
        statusText.style.color = '#10b981';
        
        if (zone) {
            zone.classList.add('upload-success');
        }
        
        showToast('Document Attached', 'Aadhaar document uploaded to queue.', '📄');
    };
    reader.readAsDataURL(file);
}

/* Beautiful Interactive Aadhaar Document Modal Preview */
function viewAadharDoc(docName, docData) {
    const modal = document.createElement('div');
    modal.className = 'aadhar-modal-overlay';
    modal.onclick = (e) => {
        if (e.target === modal || e.target.classList.contains('modal-close-btn') || e.target.closest('.modal-close-btn')) {
            modal.remove();
        }
    };
    
    let previewContent = '';
    if (docData && docData.startsWith('data:image/')) {
        previewContent = `<img src="${docData}" class="modal-preview-img" alt="Aadhaar preview">`;
    } else if (docData && docData.startsWith('data:application/pdf')) {
        previewContent = `<div class="modal-preview-pdf">
            <svg viewBox="0 0 24 24" width="60" height="60" stroke="currentColor" stroke-width="1.5" fill="none"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/></svg>
            <p style="margin-top:10px; font-weight:600;">PDF Document Attached</p>
            <span class="pdf-name" style="font-size:12px; color:var(--text-muted);">${docName}</span>
        </div>`;
    } else {
        previewContent = `<div class="mock-aadhar-preview">
            <div class="mock-aadhar-card">
                <div class="mac-header">
                    <img src="data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 100 100' fill='%23ff9933'><circle cx='50' cy='50' r='50'/></svg>" alt="Gov Logo" style="width:24px;height:24px;border-radius:50%;">
                    <div>
                        <h5>Government of India</h5>
                        <h6>Unique Identification Authority of India</h6>
                    </div>
                </div>
                <div class="mac-body">
                    <div class="mac-photo">
                        <svg viewBox="0 0 24 24" width="40" height="40" fill="%236b7280"><path d="M12 12c2.21 0 4-1.79 4-4s-1.79-4-4-4-4 1.79-4 4 1.79 4 4 4zm0 2c-2.67 0-8 1.34-8 4v2h16v-2c0-2.66-5.33-4-8-4z"/></svg>
                    </div>
                    <div class="mac-info">
                        <p><strong>Name:</strong> Roomify Room Member</p>
                        <p><strong>DOB:</strong> 12/06/1997</p>
                        <p><strong>Gender:</strong> Male / Female</p>
                    </div>
                </div>
                <div class="mac-number" style="font-family: monospace; font-size: 14px; font-weight: 700; margin-top: 10px; text-align: center; letter-spacing: 2px;">xxxx-xxxx-xxxx</div>
            </div>
            <p class="mock-desc" style="font-size: 11px; color: var(--text-muted); margin-top: 12px;">Simulated verified Aadhaar document preview:<br><strong>${docName}</strong></p>
        </div>`;
    }
    
    modal.innerHTML = `
        <div class="aadhar-modal-content glass-card">
            <div class="modal-header">
                <h3>Aadhaar Document Viewer</h3>
                <button class="modal-close-btn">
                    <svg viewBox="0 0 24 24" width="20" height="20" stroke="currentColor" stroke-width="2" fill="none"><line x1="18" y1="6" x2="6" y2="18"></line><line x1="6" y1="6" x2="18" y2="18"/></svg>
                </button>
            </div>
            <div class="modal-body">
                ${previewContent}
            </div>
            <div class="modal-footer">
                <button class="btn btn-secondary btn-sm" onclick="this.closest('.aadhar-modal-overlay').remove()">Close Document</button>
            </div>
        </div>
    `;
    document.body.appendChild(modal);
}

/* ==========================================================================
   UNIFIED LOGIN LOGIC
   ========================================================================== */

let currentLoginMode = 'pass';
let generatedOtpCode = null;
let otpTargetMobile = null;

function switchLoginMode(mode) {
    currentLoginMode = mode;
    const tabPass = document.getElementById('tab-pass');
    const tabOtp = document.getElementById('tab-otp');
    const passForm = document.getElementById('unified-login-form');
    const otpForm = document.getElementById('otp-login-form');
    const errorAlert = document.getElementById('login-error-alert');
    
    errorAlert.classList.add('hidden');
    errorAlert.style.background = '';
    errorAlert.style.borderColor = '';
    errorAlert.style.color = '';
    
    if (mode === 'pass') {
        tabPass.classList.add('active');
        tabOtp.classList.remove('active');
        passForm.classList.remove('hidden');
        otpForm.classList.add('hidden');
    } else {
        tabPass.classList.remove('active');
        tabOtp.classList.add('active');
        passForm.classList.add('hidden');
        otpForm.classList.remove('hidden');
        
        // Reset OTP state
        document.getElementById('otp-input-group').classList.add('hidden');
        document.getElementById('otp-verify-btn').classList.add('hidden');
        document.getElementById('login-mobile').disabled = false;
        document.getElementById('send-otp-btn').textContent = 'Send OTP';
        generatedOtpCode = null;
        otpTargetMobile = null;
    }
}

function sendSimulatedOtp() {
    const mobileInput = document.getElementById('login-mobile').value.trim();
    const errorAlert = document.getElementById('login-error-alert');
    errorAlert.classList.add('hidden');
    errorAlert.style.background = '';
    errorAlert.style.borderColor = '';
    errorAlert.style.color = '';
    
    if (mobileInput.length !== 10) {
        errorAlert.textContent = '❌ Please enter a valid 10-digit mobile number.';
        errorAlert.classList.remove('hidden');
        showToast('Invalid Mobile', 'Mobile number must be 10 digits.', '❌');
        return;
    }
    
    // Check if member exists and is active
    const member = state.activeMembers.find(m => m.mobile === mobileInput);
    if (!member) {
        errorAlert.textContent = '❌ Mobile number not registered or approved.';
        errorAlert.classList.remove('hidden');
        showToast('Not Found', 'No approved member with this mobile.', '❌');
        return;
    }
    
    if (member.status === 'deactivated') {
        errorAlert.textContent = '❌ Account has been deactivated. Please contact the administrator.';
        errorAlert.classList.remove('hidden');
        showToast('Login Blocked', 'This account has been deactivated.', '❌');
        return;
    }
    
    // Generate simulated OTP
    generatedOtpCode = Math.floor(1000 + Math.random() * 9000).toString();
    otpTargetMobile = mobileInput;
    
    // Show input fields
    document.getElementById('otp-input-group').classList.remove('hidden');
    document.getElementById('otp-verify-btn').classList.remove('hidden');
    document.getElementById('login-mobile').disabled = true;
    document.getElementById('send-otp-btn').textContent = 'Resend';
    
    // Render dynamic overlay message with high-fidelity simulated SMS toast!
    showToast('💬 SMS Simulator', `Simulated SMS sent to ${mobileInput}: "${generatedOtpCode} is your Roomify OTP."`, '✉️');
    
    // Also display inside error alert for easy copy-paste
    errorAlert.textContent = `💬 SMS Simulator: Use OTP ${generatedOtpCode} to sign in.`;
    errorAlert.classList.remove('hidden');
    errorAlert.style.background = 'rgba(99, 102, 241, 0.1)';
    errorAlert.style.borderColor = 'rgba(99, 102, 241, 0.3)';
    errorAlert.style.color = 'var(--color-primary)';
}

function handleOtpLoginSubmit(event) {
    event.preventDefault();
    const enteredOtp = document.getElementById('login-otp').value.trim();
    const errorAlert = document.getElementById('login-error-alert');
    errorAlert.classList.add('hidden');
    
    if (enteredOtp !== generatedOtpCode) {
        errorAlert.textContent = '❌ Invalid OTP. Please try again.';
        errorAlert.classList.remove('hidden');
        errorAlert.style.background = '';
        errorAlert.style.borderColor = '';
        errorAlert.style.color = '';
        showToast('Verification Failed', 'Invalid OTP code entered.', '❌');
        return;
    }
    
    // Retrieve member and log in
    const member = state.activeMembers.find(m => m.mobile === otpTargetMobile);
    if (!member) return;
    
    state.sessionMember = member;
    state.sessionAdmin = false;
    saveState();
    
    document.getElementById('otp-login-form').reset();
    switchAppView('dashboard');
    renderMemberDashboard();
    
    showToast('Login Successful', `Welcome back, ${member.fullname}!`, '🔓');
}

function handleUnifiedLogin(event) {
    event.preventDefault();
    
    const usernameInput = document.getElementById('login-username').value.trim();
    const passwordInput = document.getElementById('login-password').value.trim();
    const errorAlert = document.getElementById('login-error-alert');
    
    errorAlert.classList.add('hidden');
    
    // 1. Check Admin Credentials
    if (usernameInput.toLowerCase() === 'admin' && passwordInput === 'admin') {
        state.sessionAdmin = true;
        state.sessionMember = null;
        saveState();
        
        document.getElementById('unified-login-form').reset();
        switchAppView('admin');
        switchAdminTab('dashboard');
        renderAdminDashboard();
        showToast('Access Granted', 'Welcome to Roomify administrative console.', '🔓');
        return;
    }
    
    // 2. Check Member Credentials
    const member = state.activeMembers.find(m => m.username === usernameInput && m.password === passwordInput);
    if (member) {
        if (member.status === 'deactivated') {
            errorAlert.textContent = '❌ Account has been deactivated. Please contact the administrator.';
            errorAlert.classList.remove('hidden');
            showToast('Login Blocked', 'This account has been deactivated.', '❌');
            return;
        }
        state.sessionMember = member;
        state.sessionAdmin = false;
        saveState();
        
        document.getElementById('unified-login-form').reset();
        switchAppView('dashboard');
        renderMemberDashboard();
        showToast('Login Successful', `Welcome back, ${member.fullname}!`, '🔓');
        return;
    }
    
    // 3. Fallback: Invalid Credentials
    errorAlert.classList.remove('hidden');
    showToast('Login Failed', 'Invalid username or password credentials.', '❌');
}

function handleLogout() {
    const confirmed = window.confirm('Are you sure you want to log out?');
    if (!confirmed) {
        showToast('Logout Cancelled', 'You are still logged in.', '↩');
        return;
    }

    state.sessionAdmin = false;
    state.sessionMember = null;
    saveState();
    
    appNavStack = ['login'];
    switchViewDirectly('login');
    showToast('Logged Out', 'Successfully cleared active session.', '🏠');
}

function handleLogoutSilently() {
    state.sessionAdmin = false;
    state.sessionMember = null;
    saveState();
}

// Auto Admin Login Bypass shortcut for testing
function autoAdminLogin() {
    state.sessionAdmin = true;
    state.sessionMember = null;
    saveState();
    
    switchAppView('admin');
    renderAdminDashboard();
    showToast('Bypass Active', 'Logged in as Admin to review registrations.', '🔐');
}

/* ==========================================================================
   MEMBER SIGNUP WORKFLOW
   ========================================================================== */

// Page 1: Basic Info Submission
function handleSignup1(event) {
    event.preventDefault();
    
    const fullname = document.getElementById('member-fullname').value.trim();
    const mobile = document.getElementById('member-mobile').value.trim();
    const fatherMobile = document.getElementById('member-father-mobile').value.trim();
    const aadhar = document.getElementById('member-aadhar').value.trim();
    const email = document.getElementById('member-email').value.trim();
    const address = document.getElementById('member-address').value.trim();
    
    const aadharDocName = document.getElementById('member-aadhar-doc-name').value;
    const aadharDocData = document.getElementById('member-aadhar-doc-data').value;
    
    // Strict validations
    if (!/^[a-zA-Z\s]+$/.test(fullname)) {
        showToast('Validation Error', 'Full Name must contain only alphabets and spaces.', '⚠️');
        return;
    }
    
    if (!/^[0-9]{10}$/.test(mobile)) {
        showToast('Validation Error', 'Mobile Number must be exactly 10 digits.', '⚠️');
        return;
    }
    
    if (!/^[0-9]{10}$/.test(fatherMobile)) {
        showToast('Validation Error', "Father's Mobile Number must be exactly 10 digits.", '⚠️');
        return;
    }
    
    if (!/^\d{4}-\d{4}-\d{4}$/.test(aadhar)) {
        showToast('Validation Error', 'Aadhar Number must be exactly 12 digits formatted as 1234-1234-1234.', '⚠️');
        return;
    }
    
    if (!aadharDocName) {
        showToast('Validation Error', 'Please attach your Aadhaar Card document.', '⚠️');
        return;
    }
    
    if (email && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
        showToast('Validation Error', 'Please enter a valid email address format.', '⚠️');
        return;
    }
    
    if (address.length < 5) {
        showToast('Validation Error', 'Permanent Address must be at least 5 characters.', '⚠️');
        return;
    }
    
    // Store in temp object
    tempSignupDetails = { fullname, mobile, fatherMobile, aadhar, email, address, aadharDocName, aadharDocData };
    
    // Advance to Step 2
    switchAppView('signup-2');
}

// Page 2: Financial Info & Submit Application
function handleSignupSubmit(event) {
    event.preventDefault();
    
    const depositVal = document.getElementById('member-deposit').value;
    const joindate = document.getElementById('member-joindate').value;
    
    const deposit = parseFloat(depositVal);
    
    if (isNaN(deposit) || deposit < 0) {
        showToast('Input Error', 'Please provide a valid deposit amount.', '⚠️');
        return;
    }
    
    // Generate Registration Request Object
    const newRequest = {
        id: 'req_' + Date.now(),
        fullname: tempSignupDetails.fullname,
        mobile: tempSignupDetails.mobile,
        fatherMobile: tempSignupDetails.fatherMobile,
        aadhar: tempSignupDetails.aadhar,
        email: tempSignupDetails.email,
        address: tempSignupDetails.address,
        aadharDocName: tempSignupDetails.aadharDocName || 'Aadhaar_Document.pdf',
        aadharDocData: tempSignupDetails.aadharDocData || '',
        deposit: deposit,
        joindate: joindate,
        status: 'pending',
        timestamp: new Date().toLocaleString()
    };
    
    state.pendingRequests.push(newRequest);
    saveState();
    dispatchNotification('New Request Received', `A new room registration request from ${newRequest.fullname} is pending approval.`, 'request');
    
    // Update Member Phone Status view details
    updateStatusSummaryCard(newRequest);
    
    // Clear forms
    document.getElementById('signup-form-1').reset();
    document.getElementById('signup-form-2').reset();
    tempSignupDetails = {};
    
    // Go to status view
    switchAppView('status');
    
    // Re-render Admin Panel lists
    renderAdminDashboard();
    
    // Alert Admin with dual sync effect
    showToast('📢 Signup Success', 'Application uploaded! Review pending in Admin Console.', '📝');
}

// Update Status Screen details
function updateStatusSummaryCard(request) {
    document.getElementById('status-summary-name').textContent = request.fullname;
    document.getElementById('status-summary-mobile').textContent = request.mobile;
    document.getElementById('status-summary-father-mobile').textContent = request.fatherMobile || '-';
    
    const docEl = document.getElementById('status-summary-aadhar-doc');
    if (docEl) {
        docEl.innerHTML = `<a href="#" onclick="viewAadharDoc('${request.aadharDocName || 'Aadhaar_Doc.pdf'}', '${request.aadharDocData || ''}')" style="color:var(--color-primary);text-decoration:underline;">📄 ${request.aadharDocName || 'Aadhaar_Doc.pdf'}</a>`;
    }
    
    document.getElementById('status-summary-deposit').textContent = '₹' + request.deposit.toLocaleString('en-IN');
    
    const badge = document.getElementById('status-summary-badge');
    const title = document.getElementById('status-title');
    const desc = document.getElementById('status-desc');
    const iconBox = document.getElementById('status-display-icon');
    
    const credBox = document.getElementById('approved-credentials-box');
    const bypassBtn = document.getElementById('status-bypass-btn');
    
    // Set view according to status
    if (request.status === 'pending') {
        badge.textContent = 'Pending Review';
        badge.className = 'status-badge-inline badge-warning';
        title.textContent = 'Application Submitted';
        desc.textContent = 'Your registration is currently under review by the Administrator.';
        
        iconBox.className = 'status-icon-box status-pending';
        iconBox.innerHTML = `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"></circle><polyline points="12 6 12 12 16 14"></polyline></svg>`;
        
        credBox.classList.add('hidden');
        bypassBtn.classList.remove('hidden');
    } else if (request.status === 'approved') {
        badge.textContent = 'Approved';
        badge.className = 'status-badge-inline badge-success';
        title.textContent = 'Application Approved';
        desc.textContent = 'Congratulations! The Admin has verified your details and assigned you a room.';
        
        iconBox.className = 'status-icon-box status-approved';
        iconBox.innerHTML = `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"></path><polyline points="22 4 12 14.01 9 11.01"></polyline></svg>`;
        
        document.getElementById('generated-username').textContent = request.username;
        document.getElementById('generated-password').textContent = request.password;
        
        credBox.classList.remove('hidden');
        bypassBtn.classList.add('hidden');
    } else if (request.status === 'rejected') {
        badge.textContent = 'Rejected';
        badge.className = 'status-badge-inline badge-danger';
        title.textContent = 'Application Rejected';
        desc.textContent = 'We regret to inform you that your room registration request was rejected by admin.';
        
        iconBox.className = 'status-icon-box status-rejected';
        iconBox.innerHTML = `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"></circle><line x1="15" y1="9" x2="9" y2="15"></line><line x1="9" y1="9" x2="15" y2="15"></line></svg>`;
        
        credBox.classList.add('hidden');
        bypassBtn.classList.add('hidden');
    }
}

// Reset flow back to start
function resetAppFlow() {
    switchAppView('login');
    appNavStack = ['login'];
}

/* ==========================================================================
   ADMIN APP WORKFLOW: REVIEW & APPROVE/REJECT
   ========================================================================== */

// Switch between admin dashboard lists (Requests vs Active Members)
function switchAdminTab(tabName) {
    currentAdminTab = tabName;
    
    document.querySelectorAll('.admin-tab').forEach(btn => {
        btn.classList.remove('active');
    });
    document.querySelectorAll('.admin-tab-pane').forEach(pane => {
        pane.classList.remove('active');
    });
    
    document.getElementById(`tab-btn-${tabName}`).classList.add('active');
    document.getElementById(`tab-pane-${tabName}`).classList.add('active');
}

// Render dynamic elements inside Admin views
function renderAdminDashboard() {
    // Stats calculation
    const approvedMembers = state.activeMembers.filter(m => m.status === 'approved');
    const deactivatedMembers = state.activeMembers.filter(m => m.status === 'deactivated');
    
    const totalMembersCount = approvedMembers.length;
    const totalPendingCount = state.pendingRequests.length;
    const totalDeposits = approvedMembers.reduce((sum, member) => sum + member.deposit, 0);
    const totalRent = totalMembersCount * 5000; // Flat rent rate of ₹5,000 per active member
    const pastMembersCount = deactivatedMembers.length;
    
    let oldestMemberName = 'N/A';
    if (approvedMembers.length > 0) {
        const sorted = [...approvedMembers].sort((a, b) => a.joindate.localeCompare(b.joindate));
        oldestMemberName = sorted[0].fullname;
    }
    
    document.getElementById('admin-stat-members').textContent = totalMembersCount;
    document.getElementById('admin-stat-pending').textContent = totalPendingCount;
    document.getElementById('admin-stat-deposits').textContent = '₹' + totalDeposits.toLocaleString('en-IN');
    document.getElementById('admin-stat-rent').textContent = '₹' + totalRent.toLocaleString('en-IN');
    document.getElementById('admin-stat-oldest').textContent = oldestMemberName;
    document.getElementById('admin-stat-past').textContent = pastMembersCount;
    
    // Tab Request Badge counter
    const pendingBadge = document.getElementById('pending-badge-count');
    if (totalPendingCount > 0) {
        pendingBadge.textContent = totalPendingCount;
        pendingBadge.classList.remove('hidden');
    } else {
        pendingBadge.classList.add('hidden');
    }
    
    // Render Pending Requests Pane
    const pendingContainer = document.getElementById('requests-list-container');
    const pendingEmpty = document.getElementById('pending-empty-state');
    
    pendingContainer.innerHTML = '';
    
    if (state.pendingRequests.length === 0) {
        pendingEmpty.classList.remove('hidden');
    } else {
        pendingEmpty.classList.add('hidden');
        
        state.pendingRequests.forEach(req => {
            const card = document.createElement('div');
            card.className = 'request-card glass-card';
            card.innerHTML = `
                <div class="card-top-row">
                    <div class="req-name-details">
                        <span class="req-name">${req.fullname}</span>
                        <span class="req-date">Applied: ${req.timestamp}</span>
                    </div>
                    <span class="status-badge-inline badge-warning">Reviewing</span>
                </div>
                <div class="card-details-grid">
                    <div class="cg-item">
                        <span class="cg-lbl">Mobile</span>
                        <span class="cg-val">${req.mobile}</span>
                    </div>
                    <div class="cg-item">
                        <span class="cg-lbl">Father's Mobile</span>
                        <span class="cg-val">${req.fatherMobile || '-'}</span>
                    </div>
                    <div class="cg-item" style="grid-column: span 2;">
                        <span class="cg-lbl">Aadhar Number</span>
                        <span class="cg-val font-mono">${req.aadhar}</span>
                    </div>
                    <div class="cg-item" style="grid-column: span 2;">
                        <span class="cg-lbl">Aadhaar Document</span>
                        <span class="cg-val text-primary" style="display: flex; align-items: center; gap: 4px;">
                            📄 <a href="#" onclick="viewAadharDoc('${req.aadharDocName || 'Aadhaar_Doc.pdf'}', '${req.aadharDocData || ''}')" style="color: var(--color-primary); text-decoration: underline;" title="Click to view file">${req.aadharDocName || 'Aadhaar_Doc.pdf'}</a>
                        </span>
                    </div>
                    <div class="cg-item" style="grid-column: span 2;">
                        <span class="cg-lbl">Email</span>
                        <span class="cg-val">${req.email || 'N/A'}</span>
                    </div>
                    <div class="cg-item">
                        <span class="cg-lbl">Joining Month</span>
                        <span class="cg-val">${req.joindate}</span>
                    </div>
                    <div class="cg-item">
                        <span class="cg-lbl">Deposit</span>
                        <span class="cg-val text-success">₹${req.deposit.toLocaleString('en-IN')}</span>
                    </div>
                    <div class="cg-item" style="grid-column: span 2;">
                        <span class="cg-lbl">Address</span>
                        <span class="cg-val">${req.address}</span>
                    </div>
                </div>
                <div class="card-actions">
                    <button class="btn-approve" onclick="approveRequest('${req.id}')">
                        <svg viewBox="0 0 24 24" width="12" height="12" fill="none" stroke="currentColor" stroke-width="2.5"><polyline points="20 6 9 17 4 12"/></svg>
                        Approve
                    </button>
                    <button class="btn-reject" onclick="rejectRequest('${req.id}')">
                        <svg viewBox="0 0 24 24" width="12" height="12" fill="none" stroke="currentColor" stroke-width="2.5"><line x1="18" y1="6" x2="6" y2="18"></line><line x1="6" y1="6" x2="18" y2="18"/></svg>
                        Reject
                    </button>
                </div>
            `;
            pendingContainer.appendChild(card);
        });
    }
    
    // Render Active Members Pane
    const membersContainer = document.getElementById('members-list-container');
    const membersEmpty = document.getElementById('members-empty-state');
    
    membersContainer.innerHTML = '';
    
    if (state.activeMembers.length === 0) {
        membersEmpty.classList.remove('hidden');
    } else {
        membersEmpty.classList.add('hidden');
        
        state.activeMembers.forEach(mem => {
            const card = document.createElement('div');
            card.className = `member-card glass-card ${mem.status === 'deactivated' ? 'deactivated-member-card' : ''}`;
            if (mem.status === 'deactivated') {
                card.style.opacity = '0.65';
            }
            
            const pic = mem.profilePic || `data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 100 100' fill='%238b5cf6'><circle cx='50' cy='50' r='50'/><path d='M20,80 C20,60 30,50 50,50 C70,50 80,60 80,80' fill='none' stroke='white' stroke-width='6'/><circle cx='50' cy='30' r='15' fill='white'/></svg>`;
            const statusBadge = mem.status === 'deactivated'
                ? `<span class="status-badge-inline badge-danger" style="font-size: 8px; background: rgba(239, 68, 68, 0.2); color: #f87171; border: 1px solid rgba(239, 68, 68, 0.3);">Deactivated</span>`
                : `<span class="status-badge-inline badge-success" style="font-size: 8px;">${mem.roomNumber}</span>`;
            
            card.innerHTML = `
                <div class="member-card-row">
                    <div class="member-avatar">
                        <img src="${pic}" alt="Member pic">
                    </div>
                    <div class="member-info-panel">
                        <div class="card-top-row">
                            <span class="req-name">${mem.fullname}</span>
                            ${statusBadge}
                        </div>
                        <span class="req-date">Mobile: ${mem.mobile}</span>
                    </div>
                </div>
                <div class="card-details-grid">
                    <div class="cg-item">
                        <span class="cg-lbl">Deposit Paid</span>
                        <span class="cg-val text-success">₹${mem.deposit.toLocaleString('en-IN')}</span>
                    </div>
                    <div class="cg-item">
                        <span class="cg-lbl">Joining Month</span>
                        <span class="cg-val">${mem.joindate}</span>
                    </div>
                    <div class="cg-item" style="grid-column: span 2;">
                        <span class="cg-lbl">Father's Mobile (Alt)</span>
                        <span class="cg-val">${mem.fatherMobile || '-'}</span>
                    </div>
                    <div class="cg-item" style="grid-column: span 2;">
                        <span class="cg-lbl">Aadhaar Document</span>
                        <span class="cg-val text-primary" style="display: flex; align-items: center; gap: 4px;">
                            📄 <a href="#" onclick="viewAadharDoc('${mem.aadharDocName || 'Aadhaar_Doc.pdf'}', '${mem.aadharDocData || ''}')" style="color: var(--color-primary); text-decoration: underline;">${mem.aadharDocName || 'Aadhaar_Doc.pdf'}</a>
                        </span>
                    </div>
                </div>
                <div class="member-card-creds" style="display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 8px; margin-top: 8px;">
                    <div>
                        <span><strong>User:</strong> <span class="font-mono">${mem.username}</span></span>
                        <span style="margin-left: 8px;"><strong>Pass:</strong> <span class="font-mono">${mem.password}</span></span>
                    </div>
                    <div>
                        ${mem.status === 'deactivated'
                            ? `<button class="btn-approve btn-sm" onclick="reactivateMember('${mem.id}')" style="padding: 4px 10px; font-size: 10px; border-radius: 4px; line-height: 1; border: 1px solid var(--color-success); background: transparent; color: var(--color-success);">Reactivate</button>`
                            : `<button class="btn-reject btn-sm" onclick="deactivateMember('${mem.id}')" style="padding: 4px 10px; font-size: 10px; border-radius: 4px; line-height: 1; border: 1px solid var(--color-danger); background: transparent; color: var(--color-danger);">Deactivate</button>`
                        }
                    </div>
                </div>
            `;
            membersContainer.appendChild(card);
        });
    }

    renderAdminUtilityBills();
}

function renderAdminUtilityBills() {
    const billContainer = document.getElementById('admin-utility-bills-list');
    if (!billContainer) return;

    const bills = state.bills || [];
    if (bills.length === 0) {
        billContainer.innerHTML = `
            <div class="bill-item glass-card" style="justify-content: center; padding: 14px; color: var(--text-muted); font-size: 10px;">
                No light bills generated yet.
            </div>
        `;
        return;
    }

    billContainer.innerHTML = '';
    bills.forEach(bill => {
        const isPaid = bill.status === 'paid';
        const billItem = document.createElement('div');
        billItem.className = 'bill-item glass-card';
        billItem.style.marginBottom = '8px';
        billItem.innerHTML = `
            <div style="width: 100%;">
                <div style="display: flex; justify-content: space-between; gap: 10px; align-items: flex-start;">
                    <div class="bill-info">
                        <span class="bill-month" style="font-weight: 700;">${bill.month}</span>
                        <span class="bill-desc" style="font-size: 9px; color: var(--text-muted);">${bill.docName || 'Electricity Bill'} • ${bill.timestamp || ''}</span>
                    </div>
                    <div class="bill-amount-status" style="text-align: right;">
                        <span class="bill-amount" style="font-weight: 700; color: ${isPaid ? 'var(--text-main)' : 'var(--color-danger)'};">₹${bill.amount}</span>
                        <span class="status-badge-inline ${isPaid ? 'badge-success' : 'badge-danger'}" style="margin-left: 4px; font-size: 9px;">${isPaid ? 'Paid' : 'Pending'}</span>
                    </div>
                </div>
                <div style="display: flex; gap: 6px; margin-top: 8px;">
                    <button class="btn-secondary btn-sm" onclick="viewBillInvoice('${bill.docName}', '${bill.docData}', ${bill.amount}, '${bill.month}')" style="padding: 4px 8px; font-size: 9px; border-radius: 4px; border: 1px solid var(--glass-border); line-height:1.2;">🔎 View</button>
                    <button class="btn-reject btn-sm" onclick="deleteUtilityBill('${bill.id}')" style="padding: 4px 8px; font-size: 9px; border-radius: 4px; line-height:1.2;">🗑 Delete</button>
                </div>
            </div>
        `;
        billContainer.appendChild(billItem);
    });
}

// Approve Registration & Generate credentials
function approveRequest(requestId) {
    const requestIndex = state.pendingRequests.findIndex(r => r.id === requestId);
    if (requestIndex === -1) return;
    
    const request = state.pendingRequests[requestIndex];
    
    // Automatic Credential Generation Engine
    const firstWord = request.fullname.split(' ')[0].toLowerCase();
    const randomSuffix = Math.floor(100 + Math.random() * 900); // 3 random digits
    const generatedUsername = `${firstWord}${randomSuffix}`;
    
    const charList = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    let generatedPassword = '';
    for(let i=0; i<8; i++) {
        generatedPassword += charList.charAt(Math.floor(Math.random() * charList.length));
    }
    
    // Assign a mock room number between 101 and 310
    const roomNum = 'Room ' + (100 + Math.floor(Math.random() * 20) + (Math.floor(Math.random() * 3) * 100));
    
    const newMember = {
        ...request,
        status: 'approved',
        username: generatedUsername,
        password: generatedPassword,
        profilePic: '', // Initial blank, forces default SVG
        roomNumber: roomNum,
        rentHistory: [
            { month: request.joindate, amount: 5000, date: new Date().toISOString().split('T')[0], txId: 'TXN' + Math.floor(10000000 + Math.random() * 90000000), status: 'Paid' }
        ],
        billHistory: []
    };
    
    state.pendingRequests.splice(requestIndex, 1);
    state.activeMembers.push(newMember);
    saveState();
    dispatchNotification('Member Approved', `${request.fullname} has been assigned to ${roomNum}.`, 'status');
    
    // Dynamic Real-time Sync update to Member Phone Status screen
    updateStatusSummaryCard(newMember);
    
    // Refresh Admin Panels
    renderAdminDashboard();
    
    // Show a beautiful modal overlay or screen notice with credentials
    showToast('🟢 Request Approved', `${request.fullname} approved. User: ${generatedUsername}, Pass: ${generatedPassword}`, '✅');
}

// Reject Registration
function rejectRequest(requestId) {
    const requestIndex = state.pendingRequests.findIndex(r => r.id === requestId);
    if (requestIndex === -1) return;
    
    const request = state.pendingRequests[requestIndex];
    request.status = 'rejected';
    
    // Remove request
    state.pendingRequests.splice(requestIndex, 1);
    saveState();
    
    // Update Member phone status screen
    updateStatusSummaryCard(request);
    
    // Refresh Admin dashboard
    renderAdminDashboard();
    
    // Toast Alert
    showToast('🔴 Request Rejected', `Application for ${request.fullname} has been rejected.`, '❌');
}

// Deactivate Member account
function deactivateMember(memberId) {
    const member = state.activeMembers.find(m => m.id === memberId);
    if (!member) return;
    member.status = 'deactivated';
    saveState();
    dispatchNotification('Account Deactivated', `${member.fullname}'s account was deactivated by the administrator.`, 'deactivate');
    renderAdminDashboard();
    showToast('🔴 Account Deactivated', `${member.fullname}'s login access is now suspended.`, '🔒');
}

// Reactivate Member account
function reactivateMember(memberId) {
    const member = state.activeMembers.find(m => m.id === memberId);
    if (!member) return;
    member.status = 'approved';
    saveState();
    dispatchNotification('Account Reactivated', `${member.fullname}'s account was reactivated by the administrator.`, 'status');
    renderAdminDashboard();
    showToast('🟢 Account Reactivated', `${member.fullname} can now log in normally.`, '🔓');
}

/* ==========================================================================
   MEMBER DASHBOARD POPULATION & EDITING
   ========================================================================== */

function renderMemberDashboard() {
    const member = state.sessionMember;
    if (!member) return;
    
    document.getElementById('dashboard-welcome-name').textContent = member.fullname;
    document.getElementById('dash-room-number').textContent = member.roomNumber;
    document.getElementById('dash-deposit-val').textContent = '₹' + member.deposit.toLocaleString('en-IN');
    document.getElementById('dash-bill-deposit-val').textContent = '₹' + member.deposit.toLocaleString('en-IN');
    
    document.getElementById('dash-email-val').textContent = member.email || 'N/A';
    document.getElementById('dash-mobile-val').textContent = member.mobile;
    document.getElementById('dash-father-mobile-val').textContent = member.fatherMobile || '-';
    document.getElementById('dash-aadhar-val').textContent = member.aadhar;
    
    const docValEl = document.getElementById('dash-aadhar-doc-val');
    if (docValEl) {
        docValEl.innerHTML = `📄 <a href="#" onclick="viewAadharDoc('${member.aadharDocName || 'Aadhaar_Doc.pdf'}', '${member.aadharDocData || ''}')" style="color: var(--color-primary); text-decoration: underline;" title="Click to view file">${member.aadharDocName || 'Aadhaar_Doc.pdf'}</a>`;
    }
    
    document.getElementById('dash-address-val').textContent = member.address;
    
    // Format Month
    const [year, month] = member.joindate.split('-');
    const monthNames = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
    const monthName = monthNames[parseInt(month) - 1] || 'Jun';
    document.getElementById('dash-joindate-val').textContent = `${monthName} ${year}`;
    document.getElementById('dash-bill-month').textContent = `${monthName} ${year}`;
    
    // Profile Images inside Member views
    const pic = member.profilePic || `data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 100 100' fill='%236366f1'><circle cx='50' cy='50' r='50'/><path d='M20,80 C20,60 30,50 50,50 C70,50 80,60 80,80' fill='none' stroke='white' stroke-width='6'/><circle cx='50' cy='30' r='15' fill='white'/></svg>`;
    
    document.getElementById('dashboard-profile-img').src = pic;
    document.getElementById('edit-profile-img').src = pic;
    
    // Pre-populate Account updates screen
    document.getElementById('edit-username').value = member.username;
    document.getElementById('edit-password').value = member.password;
    document.getElementById('edit-mobile').value = member.mobile;

    // Calculate dynamic stats
    const totalRent = (member.rentHistory || []).reduce((sum, item) => sum + item.amount, 0);
    document.getElementById('dash-total-rent-val').textContent = '₹' + totalRent.toLocaleString('en-IN');

    // Render Rent History
    const rentHistoryList = document.getElementById('dash-rent-history-list');
    if (rentHistoryList) {
        rentHistoryList.innerHTML = '';
        const history = member.rentHistory || [];
        if (history.length === 0) {
            rentHistoryList.innerHTML = `
                <div class="bill-item glass-card" style="justify-content: center; padding: 16px; color: var(--text-muted); font-size: 10px;">
                    No rent payments recorded yet.
                </div>
            `;
        } else {
            history.forEach(item => {
                const hItem = document.createElement('div');
                hItem.className = 'bill-item glass-card';
                hItem.style.marginBottom = '8px';
                hItem.innerHTML = `
                    <div style="width: 100%; display: flex; justify-content: space-between; align-items: center;">
                        <div class="bill-info">
                            <span class="bill-month" style="font-weight: 700;">${item.month}</span>
                            <span class="bill-desc" style="font-size: 9px; color: var(--text-muted);">TxID: ${item.txId} • Paid on ${item.date}</span>
                        </div>
                        <div class="bill-amount-status" style="text-align: right;">
                            <span class="bill-amount" style="font-weight: 700; color: var(--color-success);">₹${item.amount}</span>
                            <span class="status-badge-inline badge-success" style="margin-left: 4px; font-size: 9px;">Paid</span>
                        </div>
                    </div>
                `;
                rentHistoryList.appendChild(hItem);
            });
        }
    }

    // Render Bill History
    const billHistoryList = document.getElementById('dash-bill-history-list');
    if (billHistoryList) {
        billHistoryList.innerHTML = '';
        const history = member.billHistory || [];
        if (history.length === 0) {
            billHistoryList.innerHTML = `
                <div class="bill-item glass-card" style="justify-content: center; padding: 16px; color: var(--text-muted); font-size: 10px;">
                    No utility bills paid yet.
                </div>
            `;
        } else {
            history.forEach(item => {
                const hItem = document.createElement('div');
                hItem.className = 'bill-item glass-card';
                hItem.style.marginBottom = '8px';
                hItem.innerHTML = `
                    <div style="width: 100%; display: flex; justify-content: space-between; align-items: center;">
                        <div class="bill-info">
                            <span class="bill-month" style="font-weight: 700;">${item.month}</span>
                            <span class="bill-desc" style="font-size: 9px; color: var(--text-muted);">TxID: ${item.txId} • Paid on ${item.date}</span>
                        </div>
                        <div class="bill-amount-status" style="text-align: right;">
                            <span class="bill-amount" style="font-weight: 700; color: var(--color-success);">₹${item.amount}</span>
                            <span class="status-badge-inline badge-success" style="margin-left: 4px; font-size: 9px;">Paid</span>
                        </div>
                    </div>
                `;
                billHistoryList.appendChild(hItem);
            });
        }
    }
    // Render Utility Electricity Invoices dynamically
    const utilityList = document.getElementById('dash-utility-list');
    if (utilityList) {
        utilityList.innerHTML = '';
        const activeBills = state.bills || [];
        
        if (activeBills.length === 0) {
            utilityList.innerHTML = `
                <div class="bill-item glass-card" style="justify-content: center; padding: 16px; color: var(--text-muted); font-size: 10px;">
                    No electricity or utility bills generated yet.
                </div>
            `;
        } else {
            activeBills.forEach(bill => {
                const billItem = document.createElement('div');
                billItem.className = 'bill-item glass-card';
                billItem.style.marginBottom = '8px';
                
                const isPaid = bill.status === 'paid';
                
                let actionBtnHTML = '';
                if (!isPaid) {
                    actionBtnHTML = `
                        <div style="display: flex; gap: 6px; margin-top: 6px;">
                            <button class="btn-approve btn-sm" onclick="viewBillInvoice('${bill.docName}', '${bill.docData}', ${bill.amount}, '${bill.month}')" style="padding: 4px 8px; font-size: 9px; border-radius: 4px; line-height:1.2;">🔎 View Invoice</button>
                            <button class="btn-primary btn-sm" onclick="payUtilityBill('${bill.id}')" style="padding: 4px 8px; font-size: 9px; border-radius: 4px; background: var(--color-success); border-color: var(--color-success); line-height:1.2;">💳 Pay</button>
                        </div>
                    `;
                } else {
                    actionBtnHTML = `
                        <button class="btn-secondary btn-sm" onclick="viewBillInvoice('${bill.docName}', '${bill.docData}', ${bill.amount}, '${bill.month}')" style="padding: 4px 8px; font-size: 9px; border-radius: 4px; margin-top: 6px; border: 1px solid var(--glass-border); line-height:1.2;">🔎 View Receipt</button>
                    `;
                }
                
                billItem.innerHTML = `
                    <div style="width: 100%;">
                        <div style="display: flex; justify-content: space-between; align-items: center;">
                            <div class="bill-info">
                                <span class="bill-month" style="font-weight: 700;">${bill.month}</span>
                                <span class="bill-desc" style="font-size: 9px; color: var(--text-muted);">Electricity Bill</span>
                            </div>
                            <div class="bill-amount-status" style="text-align: right;">
                                <span class="bill-amount" style="font-weight: 700; color: ${isPaid ? 'var(--text-main)' : 'var(--color-danger)'};">₹${bill.amount}</span>
                                <span class="status-badge-inline ${isPaid ? 'badge-success' : 'badge-danger'}" style="margin-left: 4px; font-size: 9px;">${isPaid ? 'Paid' : 'Pending'}</span>
                            </div>
                        </div>
                        ${actionBtnHTML}
                    </div>
                `;
                utilityList.appendChild(billItem);
            });
        }
    }
}

// Profile preset selector
function selectPresetAvatar(url) {
    // Un-highlight previous selects
    document.querySelectorAll('.avatar-select-item').forEach(img => {
        img.classList.remove('selected');
        if (img.src === url) {
            img.classList.add('selected');
        }
    });
    
    // Update preview image
    document.getElementById('edit-profile-img').src = url;
}

// Custom file image upload reader
function handleCustomAvatarUpload(event) {
    const file = event.target.files[0];
    if (!file) return;
    
    if (!file.type.startsWith('image/')) {
        showToast('Format Error', 'Please select a valid image file format.', '⚠️');
        return;
    }
    
    const reader = new FileReader();
    reader.onload = function(e) {
        const dataUrl = e.target.result;
        
        // Remove selection highlight on presets
        document.querySelectorAll('.avatar-select-item').forEach(img => {
            img.classList.remove('selected');
        });
        
        // Set preview
        document.getElementById('edit-profile-img').src = dataUrl;
        showToast('Image Loaded', 'Custom profile picture prepared.', '📸');
    };
    reader.readAsDataURL(file);
}

// Submit Profile and account edits
function handleAccountUpdate(event) {
    event.preventDefault();
    
    const newUsername = document.getElementById('edit-username').value.trim();
    const newPassword = document.getElementById('edit-password').value.trim();
    const newMobile = document.getElementById('edit-mobile').value.trim();
    const currentAvatarUrl = document.getElementById('edit-profile-img').src;
    
    if (newUsername.length < 3) {
        showToast('Validation Error', 'Username must be at least 3 characters.', '⚠️');
        return;
    }
    
    if (newPassword.length < 4) {
        showToast('Validation Error', 'Password must be at least 4 characters.', '⚠️');
        return;
    }
    
    if (newMobile.length !== 10) {
        showToast('Validation Error', 'Mobile number must be exactly 10 digits.', '⚠️');
        return;
    }
    
    const currentMemberId = state.sessionMember.id;
    
    // Update database array item
    const memberIndex = state.activeMembers.findIndex(m => m.id === currentMemberId);
    
    if (memberIndex !== -1) {
        state.activeMembers[memberIndex].username = newUsername;
        state.activeMembers[memberIndex].password = newPassword;
        state.activeMembers[memberIndex].mobile = newMobile;
        state.activeMembers[memberIndex].profilePic = currentAvatarUrl;
        
        // Update current session object
        state.sessionMember = state.activeMembers[memberIndex];
        saveState();
        
        // Re-render interfaces
        renderMemberDashboard();
        renderAdminDashboard();
        
        // Redirect to Dashboard
        switchAppView('dashboard');
        
        showToast('Profile Updated', 'Your profile adjustments have been synchronized.', '👤');
    } else {
        showToast('Error', 'Unable to resolve your active member record.', '❌');
    }
}

/* ==========================================================================
   ADMIN UTILITY LIGHT BILL GENERATOR SYSTEM
   ========================================================================== */

function simulateBillAttachment() {
    tempBillAttachName = 'Electricity_Receipt_' + (100 + Math.floor(Math.random() * 900)) + '.png';
    // Beautiful base64 blue/green electricity invoice design block
    tempBillAttachData = 'data:image/svg+xml;utf8,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 400 500" fill="%23f3ece2"><rect width="400" height="500" rx="10" fill="%23fbf8f5" stroke="%238b5cf6" stroke-width="4"/><path d="M0 0h400v80H0z" fill="%238b5cf6"/><text x="20" y="50" fill="white" font-family="sans-serif" font-size="22" font-weight="bold">UTILITY BILL INVOICE</text><text x="20" y="130" fill="%233c3630" font-family="sans-serif" font-size="14" font-weight="bold">ELECTRICITY BOARD OF PUNE</text><text x="20" y="160" fill="%238e8275" font-family="sans-serif" font-size="11">Bill Number: EL-9883710</text><line x1="20" y1="180" x2="380" y2="180" stroke="%23f3ece2" stroke-width="2"/><text x="20" y="210" fill="%238e8275" font-family="sans-serif" font-size="12">Consumer Category: Domestic</text><text x="20" y="235" fill="%238e8275" font-family="sans-serif" font-size="12">Duty Cycle: 30 Days</text><line x1="20" y1="260" x2="380" y2="260" stroke="%23f3ece2" stroke-width="2"/><text x="20" y="300" fill="%233c3630" font-family="sans-serif" font-size="16" font-weight="bold">TOTAL DUE AMOUNT:</text><text x="20" y="340" fill="%2310b981" font-family="sans-serif" font-size="32" font-weight="bold">₹AMOUNT_PLACEHOLDER</text><text x="20" y="380" fill="%23ef4444" font-family="sans-serif" font-size="12" font-weight="bold">DUE DATE: 15th OF MONTH_PLACEHOLDER</text><circle cx="320" cy="330" r="40" fill="none" stroke="%2310b981" stroke-width="4"/><text x="295" y="335" fill="%2310b981" font-family="sans-serif" font-size="12" font-weight="bold">MOCK</text></svg>';
    
    const fileLabel = document.getElementById('bill-attach-filename');
    if (fileLabel) {
        fileLabel.textContent = tempBillAttachName;
        fileLabel.style.color = 'var(--color-success)';
    }
    showToast('Proof Attached', 'Mock electricity receipt photo attached successfully.', '⚡');
}

function issueUtilityBill(event) {
    if (event) event.preventDefault();
    const monthVal = document.getElementById('util-bill-month').value;
    const amountVal = document.getElementById('util-bill-amount').value;
    
    if (!monthVal || !amountVal) {
        showToast('Error', 'Please fill in all mandatory fields.', '❌');
        return;
    }
    
    // Format Month
    const dateObj = new Date(monthVal + '-02');
    const monthName = dateObj.toLocaleString('default', { month: 'long', year: 'numeric' });
    
    // Use attached proof or default dummy receipt
    const finalDocName = tempBillAttachName || 'Electricity_Receipt_' + monthVal + '.png';
    let finalDocData = tempBillAttachData || '';
    if (!finalDocData) {
        // Generate default dummy data
        finalDocData = 'data:image/svg+xml;utf8,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 400 500" fill="%23f3ece2"><rect width="400" height="500" rx="10" fill="%23fbf8f5" stroke="%238b5cf6" stroke-width="4"/><path d="M0 0h400v80H0z" fill="%238b5cf6"/><text x="20" y="50" fill="white" font-family="sans-serif" font-size="22" font-weight="bold">UTILITY BILL INVOICE</text><text x="20" y="130" fill="%233c3630" font-family="sans-serif" font-size="14" font-weight="bold">ELECTRICITY BOARD OF PUNE</text><text x="20" y="160" fill="%238e8275" font-family="sans-serif" font-size="11">Bill Number: EL-9883710</text><line x1="20" y1="180" x2="380" y2="180" stroke="%23f3ece2" stroke-width="2"/><text x="20" y="210" fill="%238e8275" font-family="sans-serif" font-size="12">Consumer Category: Domestic</text><text x="20" y="235" fill="%238e8275" font-family="sans-serif" font-size="12">Duty Cycle: 30 Days</text><line x1="20" y1="260" x2="380" y2="260" stroke="%23f3ece2" stroke-width="2"/><text x="20" y="300" fill="%233c3630" font-family="sans-serif" font-size="16" font-weight="bold">TOTAL DUE AMOUNT:</text><text x="20" y="340" fill="%2310b981" font-family="sans-serif" font-size="32" font-weight="bold">₹AMOUNT_PLACEHOLDER</text><text x="20" y="380" fill="%23ef4444" font-family="sans-serif" font-size="12" font-weight="bold">DUE DATE: 15th OF MONTH_PLACEHOLDER</text><circle cx="320" cy="330" r="40" fill="none" stroke="%2310b981" stroke-width="4"/><text x="295" y="335" fill="%2310b981" font-family="sans-serif" font-size="12" font-weight="bold">MOCK</text></svg>';
    }
    
    // Inject dynamic values into simulated SVG text
    finalDocData = finalDocData.replace('AMOUNT_PLACEHOLDER', amountVal).replace('MONTH_PLACEHOLDER', monthName.toUpperCase());
    
    const newBill = {
        id: 'bill_' + Date.now() + '_' + Math.floor(Math.random() * 1000),
        month: monthName,
        amount: parseFloat(amountVal),
        docName: finalDocName,
        docData: finalDocData,
        timestamp: new Date().toLocaleString(),
        status: 'pending'
    };
    
    if (!state.bills) state.bills = [];
    state.bills.unshift(newBill);
    saveState();
    
    // Notify all members
    dispatchNotification('⚡ Utility Bill Generated', `Electricity bill of ₹${amountVal} has been issued for ${monthName}.`, 'bill');
    
    // Reset admin form
    document.getElementById('admin-utility-form').reset();
    const fileLabel = document.getElementById('bill-attach-filename');
    if (fileLabel) {
        fileLabel.textContent = 'No proof attached';
        fileLabel.style.color = 'var(--text-muted)';
    }
    tempBillAttachName = '';
    tempBillAttachData = '';
    
    // Refresh admin dashboards
    renderAdminDashboard();
    
    showToast('⚡ Bill Dispatched', `Electricity bill of ₹${amountVal} generated successfully.`, '✅');
}

function deleteUtilityBill(billId) {
    if (!state.bills) state.bills = [];
    const billIndex = state.bills.findIndex(b => b.id === billId);
    if (billIndex === -1) return;

    const bill = state.bills[billIndex];
    const confirmed = window.confirm(`Delete the ${bill.month} light bill of ₹${bill.amount}?`);
    if (!confirmed) return;

    state.bills.splice(billIndex, 1);
    saveState();
    renderAdminDashboard();
    if (state.sessionMember) {
        renderMemberDashboard();
    }
    dispatchNotification('Utility Bill Deleted', `${bill.month} light bill was removed by admin.`, 'status');
    showToast('Bill Deleted', `${bill.month} light bill removed.`, '🗑');
}

function payUtilityBill(billId) {
    const bill = state.bills.find(b => b.id === billId);
    if (!bill) return;
    
    bill.status = 'paid';
    
    const member = state.sessionMember;
    if (member) {
        if (!member.billHistory) member.billHistory = [];
        member.billHistory.push({
            month: bill.month,
            amount: bill.amount,
            date: new Date().toISOString().split('T')[0],
            txId: 'TXNE' + Math.floor(10000000 + Math.random() * 90000000),
            status: 'Paid'
        });
        
        // Sync active members
        const mIdx = state.activeMembers.findIndex(m => m.id === member.id);
        if (mIdx !== -1) {
            state.activeMembers[mIdx] = member;
        }
    }
    saveState();
    
    // Notify admin
    dispatchNotification('⚡ Utility Bill Paid', `${member ? member.fullname : 'System Resident'} paid utility bill of ₹${bill.amount} for ${bill.month}.`, 'status');
    
    // Refresh member dashboard
    renderMemberDashboard();
    showToast('Payment Successful', `Utility bill of ₹${bill.amount} paid!`, '✅');
}

function viewBillInvoice(docName, docData, amount, month) {
    const modal = document.createElement('div');
    modal.className = 'aadhar-modal-overlay';
    modal.onclick = (e) => {
        if (e.target === modal || e.target.classList.contains('modal-close-btn') || e.target.closest('.modal-close-btn')) {
            modal.remove();
        }
    };
    
    let previewContent = '';
    if (docData && docData.startsWith('data:image/')) {
        previewContent = `<img src="${docData}" class="modal-preview-img" alt="Invoice receipt preview" style="max-width:100%; max-height:100%; object-fit:contain;">`;
    } else {
        previewContent = `<div class="modal-preview-pdf">
            <svg viewBox="0 0 24 24" width="60" height="60" stroke="currentColor" stroke-width="1.5" fill="none"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/></svg>
            <p style="margin-top:10px; font-weight:600;">Electricity Invoice Document</p>
            <span class="pdf-name" style="font-size:12px; color:var(--text-muted);">${docName}</span>
        </div>`;
    }
    
    modal.innerHTML = `
        <div class="aadhar-modal-card animate-scale-up" style="max-width: 380px;">
            <div class="amc-header">
                <h3>View Electricity Invoice</h3>
                <button class="modal-close-btn">
                    <svg viewBox="0 0 24 24" width="16" height="16" stroke="currentColor" stroke-width="2" fill="none"><line x1="18" y1="6" x2="6" y2="18"></line><line x1="6" y1="6" x2="18" y2="18"></line></svg>
                </button>
            </div>
            <div class="amc-body" style="padding: 16px; background: var(--bg-primary);">
                <div style="margin-bottom: 12px; text-align: center;">
                    <span style="font-size: 11px; font-weight: 700; color: var(--color-primary); background: rgba(139, 92, 246, 0.1); padding: 4px 10px; border-radius: 20px; border: 1px solid rgba(139, 92, 246, 0.2);">
                        ${month} • ₹${amount}
                    </span>
                </div>
                <div class="modal-preview-container" style="border: 1px solid var(--glass-border); border-radius: 8px; overflow: hidden; background: #fff; display: flex; align-items: center; justify-content: center; height: 350px;">
                    ${previewContent}
                </div>
            </div>
        </div>
    `;
    
    document.body.appendChild(modal);
}
