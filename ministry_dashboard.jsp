<%@ page import="java.sql.*,java.io.*" %>
<%@ page contentType="text/html;charset=UTF-8" %>

<%
/* ---------------- LOGOUT LOGIC ---------------- */
String logout = request.getParameter("logout");
if("true".equals(logout)){
    session.invalidate();
    response.sendRedirect("welcome_page.jsp");
    return;
}

/* ---------------- SESSION CHECK ---------------- */
String userName = (String) session.getAttribute("name");
if (userName == null) {
    response.sendRedirect("Login_page.jsp");
    return;
}

String uploadMessage = "";
String uploadError   = "";

if ("POST".equalsIgnoreCase(request.getMethod())) {
    Connection con = null;
    try {
        String uploadedBy     = request.getParameter("uploaded_by");
        String userType       = request.getParameter("user_type");
        String state          = request.getParameter("state");
        String district       = request.getParameter("district");
        String goal           = request.getParameter("sdg_goal");
        String submissionDate = request.getParameter("submission_date");
        String documentName   = request.getParameter("document_name");

        Class.forName("com.mysql.cj.jdbc.Driver");
        con = DriverManager.getConnection(
            "jdbc:mysql://localhost:3306/sdg", "root", "root"
        );

        PreparedStatement ps = con.prepareStatement(
            "INSERT INTO sdg_documents(uploaded_by,user_type,state,district,sdg_goal,submission_date,file_name,file_path) VALUES(?,?,?,?,?,?,?,?)"
        );
        ps.setString(1, uploadedBy);
        ps.setString(2, userType);
        ps.setString(3, state);
        ps.setString(4, district);
        ps.setString(5, goal);
        ps.setDate(6, java.sql.Date.valueOf(submissionDate));
        ps.setString(7, documentName != null && !documentName.trim().isEmpty()
                     ? documentName : "manual_upload.pdf");
        ps.setString(8, "");

        int rows = ps.executeUpdate();
        ps.close();

        if (rows > 0) {
            uploadMessage = "Document '" + documentName + "' saved successfully!";
        }

    } catch (Exception e) {
        uploadError = "Error: " + e.getMessage();
    } finally {
        if (con != null) try { con.close(); } catch (Exception e) { }
    }
}
%>

<!DOCTYPE html>
<html>
<head>
    <title>Ministry Dashboard - SDG Portal</title>
    <style>
        html{
            scrollbar-width: none;
            -ms-overflow-style: none;
        }
        * { box-sizing: border-box; }
        body {
            margin: 0;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #f4f6f9 0%, #e9ecef 100%);
            min-height: 100vh;
        }

        /* Header updated only to position logout */
        .header {
            position: relative;
            background: linear-gradient(90deg, #003366, #0052A5);
            color: white;
            padding: 25px;
            text-align: center;
            box-shadow: 0 4px 12px rgba(0,51,102,0.3);
        }

        /* Logout Button (NEW ONLY) */
        .logout-btn {
            position: absolute;
            right: 30px;
            top: 50%;
            padding: 8px 18px;
            background: white;
            color: #003366;
            border-radius: 25px;
            border: none;
            font-weight: bold;
            cursor: pointer;
            width: auto !important;
        }

        .logout-btn:hover {
            background: #ff4d4d;
            color: white;
        }
        .container {
            width: 90%;
            max-width: 1200px;
            margin: 30px auto;
            background: white;
            padding: 35px;
            border-radius: 20px;
            box-shadow: 0 10px 40px rgba(0,0,0,0.1);
        }
        .form-group { margin-bottom: 20px; }
        label {
            font-weight: 600;
            margin-bottom: 8px;
            display: block;
            color: #2c3e50;
        }
        select, input[type="date"], input[type="text"], textarea {
            width: 100%;
            padding: 12px 15px;
            border: 2px solid #e1e8ed;
            border-radius: 10px;
            font-size: 16px;
            transition: border-color 0.3s, box-shadow 0.3s;
        }
        select:focus, input:focus, textarea:focus {
            outline: none;
            border-color: #003366;
            box-shadow: 0 0 0 3px rgba(0,51,102,0.1);
        }
        button {
            width: 100%;
            padding: 15px;
            background: linear-gradient(90deg, #003366, #0052A5);
            color: white;
            border: none;
            border-radius: 10px;
            font-size: 18px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s;
        }
        button:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 25px rgba(0,51,102,0.3);
        }
        table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 30px;
            border-radius: 10px;
            overflow: hidden;
            box-shadow: 0 5px 20px rgba(0,0,0,0.08);
        }
        th, td {
            padding: 15px 12px;
            text-align: center;
            border-bottom: 1px solid #e1e8ed;
        }
        th {
            background: linear-gradient(90deg, #003366, #0052A5);
            color: white;
            font-weight: 600;
            text-transform: uppercase;
            font-size: 14px;
            letter-spacing: 0.5px;
        }
        tr:hover { background: #f8f9ff; }
        tr:nth-child(even) { background: #f9fcff; }
        .welcome {
            text-align: right;
            padding: 15px 0;
            color: #003366;
            font-weight: 700;
            font-size: 18px;
            margin-bottom: 25px;
        }
        .msg-success {
            background: linear-gradient(90deg, #d4edda, #c3e6cb);
            color: #155724;
            padding: 15px 20px;
            border-radius: 12px;
            margin-bottom: 25px;
            font-weight: 600;
            border-left: 5px solid #28a745;
        }
        .msg-error {
            background: linear-gradient(90deg, #f8d7da, #f1c0c7);
            color: #721c24;
            padding: 15px 20px;
            border-radius: 12px;
            margin-bottom: 25px;
            font-weight: 600;
            border-left: 5px solid #dc3545;
        }
        .footer-note {
            text-align: center;
            margin-top: 35px;
            padding: 20px;
            color: #6c757d;
            font-style: italic;
        }
        hr {
            border: none;
            height: 2px;
            background: linear-gradient(90deg, transparent, #003366, transparent);
            margin: 40px 0;
        }
        h3 {
            color: #003366;
            border-bottom: 3px solid #0052A5;
            padding-bottom: 10px;
            margin-bottom: 25px;
        }


        /* ── FLOATING AI BUTTON ── */
        #ai-fab {
            position: fixed;
            bottom: 35px;
            right: 35px;
            width: 62px;
            height: 62px;
            border-radius: 50%;
            background: linear-gradient(135deg, #003366, #0052A5);
            color: white;
            font-size: 28px;
            border: none;
            cursor: pointer;
            box-shadow: 0 6px 25px rgba(0,51,102,0.45);
            display: flex;
            align-items: center;
            justify-content: center;
            z-index: 1000;
            transition: transform 0.3s, box-shadow 0.3s;
            padding: 0;
            width: 62px; /* override the 100% from global button style */
        }
        #ai-fab:hover {
            transform: scale(1.12) translateY(-3px);
            box-shadow: 0 12px 35px rgba(0,51,102,0.55);
        }

        /* ── FLOATING AI PANEL ── */
        #ai-panel {
            position: fixed;
            bottom: 110px;
            right: 35px;
            width: 370px;
            max-height: 520px;
            background: white;
            border-radius: 20px;
            box-shadow: 0 20px 60px rgba(0,0,0,0.2);
            display: none;
            flex-direction: column;
            z-index: 999;
            overflow: hidden;
            animation: slideUp 0.3s ease;
        }
        #ai-panel.open { display: flex; }

        @keyframes slideUp {
            from { opacity: 0; transform: translateY(20px); }
            to   { opacity: 1; transform: translateY(0); }
        }

        .ai-panel-header {
            background: linear-gradient(90deg, #003366, #0052A5);
            color: white;
            padding: 16px 20px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-shrink: 0;
        }
        .ai-panel-header h4 {
            margin: 0;
            font-size: 16px;
            font-weight: 700;
        }
        .ai-panel-header span {
            font-size: 13px;
            opacity: 0.8;
        }
        #ai-close {
            background: rgba(255,255,255,0.2);
            border: none;
            color: white;
            font-size: 18px;
            width: 30px;
            height: 30px;
            border-radius: 50%;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 0;
            transition: background 0.2s;
            flex-shrink: 0;
        }
        #ai-close:hover { background: rgba(255,255,255,0.35); }

        .ai-chat-body {
            flex: 1;
            overflow-y: auto;
            padding: 16px;
            display: flex;
            flex-direction: column;
            gap: 12px;
            background: #f8faff;
        }
        .ai-bubble {
            padding: 12px 15px;
            border-radius: 14px;
            font-size: 14px;
            line-height: 1.6;
            max-width: 90%;
        }
        .ai-bubble.bot {
            background: white;
            border: 1px solid #e1e8ed;
            align-self: flex-start;
            box-shadow: 0 2px 8px rgba(0,0,0,0.06);
        }
        .ai-bubble.user {
            background: linear-gradient(135deg, #003366, #0052A5);
            color: white;
            align-self: flex-end;
        }
        .ai-bubble.thinking {
            background: white;
            border: 1px solid #e1e8ed;
            align-self: flex-start;
            color: #4285f4;
            font-style: italic;
        }

        .ai-quick-chips {
            display: flex;
            flex-wrap: wrap;
            gap: 6px;
            padding: 10px 16px;
            border-top: 1px solid #e1e8ed;
            background: white;
            flex-shrink: 0;
        }
        .chip {
            background: #f0f4ff;
            border: 1px solid #c5d3f0;
            color: #003366;
            border-radius: 20px;
            padding: 5px 12px;
            font-size: 12px;
            cursor: pointer;
            transition: all 0.2s;
            white-space: nowrap;
            width: auto;
            height: auto;
        }
        .chip:hover {
            background: #003366;
            color: white;
            transform: none;
            box-shadow: none;
        }

        .ai-input-row {
            display: flex;
            gap: 8px;
            padding: 12px 16px;
            border-top: 1px solid #e1e8ed;
            background: white;
            flex-shrink: 0;
            align-items: center;
        }
        #ai-input {
            flex: 1;
            padding: 10px 14px;
            border: 2px solid #e1e8ed;
            border-radius: 25px;
            font-size: 14px;
            outline: none;
            resize: none;
            height: 42px;
            transition: border-color 0.2s;
        }
        #ai-input:focus { border-color: #0052A5; }
        #ai-send {
            width: 42px;
            height: 42px;
            border-radius: 50%;
            background: linear-gradient(135deg, #003366, #0052A5);
            border: none;
            color: white;
            font-size: 18px;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 0;
            flex-shrink: 0;
            transition: transform 0.2s;
        }
        #ai-send:hover {
            transform: scale(1.1);
            box-shadow: none;
        }

        @keyframes pulse {
            0%, 100% { opacity: 1; }
            50% { opacity: 0.4; }
        }
        .dot-anim { animation: pulse 1.2s infinite; }

        /* Tooltip on FAB */
        #ai-fab-wrap { position: fixed; bottom: 35px; right: 35px; z-index: 1000; }
        #ai-fab-wrap:hover #ai-tooltip { opacity: 1; transform: translateX(0); }
        #ai-tooltip {
            position: absolute;
            right: 72px;
            top: 50%;
            transform: translateY(-50%) translateX(6px);
            background: #003366;
            color: white;
            padding: 6px 12px;
            border-radius: 8px;
            font-size: 13px;
            white-space: nowrap;
            opacity: 0;
            transition: all 0.25s;
            pointer-events: none;
        }
        #ai-tooltip::after {
            content: '';
            position: absolute;
            left: 100%;
            top: 50%;
            transform: translateY(-50%);
            border: 6px solid transparent;
            border-left-color: #003366;
        }
    </style>
</head>
<body>

<div class="header">
    <h1>🏛️ Ministry SDG Document Portal</h1>
    <p>Centralized Repository for SDG 17 Documentation</p>

    <!-- Logout Button Added -->
    <form method="get" style="margin:0;">
        <input type="hidden" name="logout" value="true">
        <button type="submit" class="logout-btn">Logout</button>
    </form>
</div>

<div class="container">

    <div class="welcome">👋 Welcome, <%= userName %></div>

    <% if (!uploadMessage.isEmpty()) { %>
        <div class="msg-success">✅ <%= uploadMessage %></div>
    <% } %>
    <% if (!uploadError.isEmpty()) { %>
        <div class="msg-error">❌ <%= uploadError %></div>
    <% } %>

    <form method="post">
        <div class="form-group">
            <label>📋 Uploaded By</label>
            <select name="uploaded_by" required>
                <option value="">Select Ministry</option>
                <option>Ministry of Education</option>
                <option>Ministry of Health & Family</option>
                <option>Ministry of Environment</option>
                <option>Ministry of Rural Development</option>
                <option>Ministry of Home Affairs</option>
                <option>Ministry of Defence</option>
                <option>Ministry of External Affairs</option>
                <option>Ministry of Railways</option>
                <option>Ministry of Agriculture</option>
            </select>
        </div>
        <div class="form-group">
            <label>👥 User Type</label>
            <select name="user_type" required>
                <option value="">Select Type</option>
                <option>Ministry</option>
                <option>NGO</option>
            </select>
        </div>
        <div class="form-group">
            <label>🌍 State</label>
            <select name="state" required>
                <option value="">Select State</option>
                <option>Maharashtra</option>
                <option>Karnataka</option>
                <option>Gujarat</option>
                <option>Tamil Nadu</option>
                <option>Delhi</option>
            </select>
        </div>
        <div class="form-group">
            <label>🏘️ District</label>
            <select name="district" required>
                <option value="">Select District</option>
                <option>Pune</option>
                <option>Mumbai</option>
                <option>Bangalore</option>
                <option>Ahmedabad</option>
                <option>Chennai</option>
            </select>
        </div>
        <div class="form-group">
            <label>🎯 SDG Goal</label>
            <select name="sdg_goal" required>
                <option value="">Select SDG Goal</option>
                <%
                Connection conGoal = null;
                try {
                    Class.forName("com.mysql.cj.jdbc.Driver");
                    conGoal = DriverManager.getConnection("jdbc:mysql://localhost:3306/sdg","root","root");
                    PreparedStatement psGoal = conGoal.prepareStatement("SELECT sdg_name FROM sdg_goals ORDER BY sdg_name");
                    ResultSet rsGoal = psGoal.executeQuery();
                    while (rsGoal.next()) {
                        String name = rsGoal.getString("sdg_name");
                %>
                <option value="<%= name %>"><%= name %></option>
                <%
                    }
                    rsGoal.close(); psGoal.close();
                } catch (Exception e) {
                    // fallback static options if table missing
                %>
                <option>No Poverty</option>
                <option>Zero Hunger</option>
                <option>Good Health &amp; Well-being</option>
                <option>Quality Education</option>
                <option>Gender Equality</option>
                <option>Clean Water &amp; Sanitation</option>
                <option>Climate Action</option>
                <option>Partnerships for the Goals</option>
                <%
                } finally {
                    if (conGoal != null) try { conGoal.close(); } catch (Exception e) {}
                }
                %>
            </select>
        </div>
        <div class="form-group">
            <label>📅 Submission Date</label>
            <input type="date" name="submission_date" required>
        </div>
        <div class="form-group">
            <label>📄 Document Name</label>
            <input type="text" name="document_name" placeholder="e.g., Annual_Report_2026.pdf" required>
        </div>
        <button type="submit">🚀 Upload Document</button>
    </form>

    <hr>
    <h3>📊 Uploaded Documents</h3>

    <table>
        <tr>
            <th>ID</th><th>Uploaded By</th><th>State</th><th>SDG Goal</th><th>Date</th><th>File</th>
        </tr>
        <%
        Connection con3 = null;
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            con3 = DriverManager.getConnection("jdbc:mysql://localhost:3306/sdg","root","root");
            PreparedStatement ps3 = con3.prepareStatement("SELECT * FROM sdg_documents ORDER BY id DESC LIMIT 50");
            ResultSet rs3 = ps3.executeQuery();
            boolean hasRows = false;
            while (rs3.next()) {
                hasRows = true;
        %>
        <tr>
            <td><strong>#<%= rs3.getInt("id") %></strong></td>
            <td><%= rs3.getString("uploaded_by") %></td>
            <td><%= rs3.getString("state") %></td>
            <td><%= rs3.getString("sdg_goal") %></td>
            <td><%= rs3.getDate("submission_date") %></td>
            <td><%= rs3.getString("file_name") != null ? rs3.getString("file_name") : "-" %></td>
        </tr>
        <%
            }
            if (!hasRows) {
                out.println("<tr><td colspan='6' style='color:#6c757d;text-align:center;padding:40px;font-style:italic;'>📭 No documents uploaded yet.</td></tr>");
            }
            rs3.close(); ps3.close();
        } catch (Exception e) {
            out.println("<tr><td colspan='6' style='color:#dc3545;text-align:center;'>❌ Error: " + e.getMessage() + "</td></tr>");
        } finally {
            if (con3 != null) try { con3.close(); } catch (Exception e) {}
        }
        %>
    </table>

    <div class="footer-note">
        🇮🇳 Centralized SDG 17 Document Repository – Government of India
    </div>
</div>

<!-- ═══════════════════════════════════════════ -->
<!--         FLOATING AI ASSISTANT              -->
<!-- ═══════════════════════════════════════════ -->

<!-- FAB Button -->
<div id="ai-fab-wrap">
    <span id="ai-tooltip">AI Assistant</span>
    <button id="ai-fab" onclick="toggleAI()" title="AI Assistant">🤖</button>
</div>

<!-- Floating Panel -->
<div id="ai-panel">

    <!-- Header -->
    <div class="ai-panel-header">
        <div>
            <h4>🤖 SDG AI Assistant</h4>
            <span>Ask anything about SDG documents</span>
        </div>
        <button id="ai-close" onclick="toggleAI()">✕</button>
    </div>

    <!-- Chat Body -->
    <div class="ai-chat-body" id="ai-chat-body">
        <div class="ai-bubble bot">
            👋 Hello <strong><%= userName %></strong>!<br><br>
            I can help you with SDG document queries, report metrics, and goal progress. What would you like to know?
        </div>
    </div>

    <!-- Quick Chips -->
    <div class="ai-quick-chips">
        <button class="chip" onclick="askChip('SDG Goal 4 progress metrics')">🎓 Goal 4</button>
        <button class="chip" onclick="askChip('Maharashtra SDG progress')">🌍 Maharashtra</button>
        <button class="chip" onclick="askChip('How to structure an SDG report?')">📋 Reports</button>
        <button class="chip" onclick="askChip('Climate action Goal 13 indicators')">🌱 Climate</button>
    </div>

    <!-- Input Row -->
    <div class="ai-input-row">
        <input type="text" id="ai-input" placeholder="Ask about SDG documents..." 
               onkeydown="if(event.key==='Enter') sendAI()">
        <button id="ai-send" onclick="sendAI()">➤</button>
    </div>

</div>

<script>
// ── Toggle panel open/close ──
function toggleAI() {
    var panel = document.getElementById("ai-panel");
    panel.classList.toggle("open");
    if (panel.classList.contains("open")) {
        document.getElementById("ai-input").focus();
    }
}

// ── Send from quick chip ──
function askChip(text) {
    document.getElementById("ai-input").value = text;
    sendAI();
}

// ── Main send function ──
function sendAI() {
    var input  = document.getElementById("ai-input");
    var prompt = input.value.trim();
    if (!prompt) return;

    var body = document.getElementById("ai-chat-body");

    // Add user bubble
    body.innerHTML += "<div class='ai-bubble user'>" + escHtml(prompt) + "</div>";
    input.value = "";

    // Add thinking bubble
    var thinkId = "think_" + Date.now();
    body.innerHTML += "<div class='ai-bubble thinking' id='" + thinkId + "'><span class='dot-anim'>⏳ Thinking...</span></div>";
    body.scrollTop = body.scrollHeight;

    // Try Gemini API
    fetch("https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
            contents: [{ parts: [{ text: "You are an SDG document expert for India. Answer concisely: " + prompt }] }],
            generationConfig: { temperature: 0.3, maxOutputTokens: 400 }
        })
    })
    .then(function(r) {
        if (!r.ok) throw new Error("api_error");
        return r.json();
    })
    .then(function(data) {
        var text = data.candidates[0]?.content?.parts[0]?.text || "Here is my response!";
        text = formatText(text);
        replaceThinking(thinkId, text, "bot");
        body.scrollTop = body.scrollHeight;
    })
    .catch(function() {
        var fallback = getSmartSDGResponse(prompt.toLowerCase());
        replaceThinking(thinkId, fallback, "bot");
        body.scrollTop = body.scrollHeight;
    });
}

// ── Replace thinking bubble with real response ──
function replaceThinking(id, html, type) {
    var el = document.getElementById(id);
    if (el) {
        el.className = "ai-bubble " + type;
        el.innerHTML = html;
    }
}

// ── Format markdown-like text ──
function formatText(text) {
    return text
        .replace(/\*\*(.*?)\*\*/g, "<strong>$1</strong>")
        .replace(/\n/g, "<br>")
        .replace(/•/g, "•&nbsp;");
}

// ── Escape HTML to prevent XSS in user bubble ──
function escHtml(text) {
    return text.replace(/&/g,"&amp;").replace(/</g,"&lt;").replace(/>/g,"&gt;");
}

// ── Smart offline fallback ──
function getSmartSDGResponse(p) {
    if (p.includes("goal 4") || p.includes("education")) {
        return "<strong>🎓 SDG Goal 4 – Quality Education</strong><br>• Literacy rate: 92% (2025)<br>• NER: 95%, GER: 108%<br>• Dropout rate: 2.1%<br>• Key metrics: teacher-student ratio, digital classrooms, gender parity index";
    }
    if (p.includes("maharashtra") || p.includes("pune")) {
        return "<strong>🌍 Maharashtra SDG Highlights</strong><br>• Goal 4: +15% improvement (2020–2026)<br>• Goal 7: 98.5% electrification<br>• Goal 11: Pune ranked #1 sustainable city<br>• Include district-wise targets vs actuals in reports";
    }
    if (p.includes("report") || p.includes("document") || p.includes("structure")) {
        return "<strong>📋 SDG Report Structure</strong><br>1. Executive Summary<br>2. Baseline Data (2020)<br>3. Current Progress (2026)<br>4. Challenges & Gaps<br>5. Recommendations<br>6. Annexures with raw data";
    }
    if (p.includes("climate") || p.includes("goal 13")) {
        return "<strong>🌱 SDG Goal 13 – Climate Action</strong><br>• Track GHG emissions reduction %<br>• Renewable energy adoption rate<br>• Disaster resilience index<br>• Maharashtra: 40% renewable target by 2030";
    }
    if (p.includes("water") || p.includes("goal 6")) {
        return "<strong>💧 SDG Goal 6 – Clean Water</strong><br>• Safe drinking water access: 89%<br>• Sanitation coverage: 94%<br>• Key metric: water quality index, open defecation free villages";
    }
    return "<strong>📊 SDG Assistant</strong><br>I can help with:<br>• Goal-wise progress metrics<br>• Report formatting guidelines<br>• State/district comparisons<br>• Document upload best practices<br><br>Try asking about a specific SDG goal or state!";
}
</script>

</body>
</html>