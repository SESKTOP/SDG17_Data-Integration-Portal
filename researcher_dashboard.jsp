<%@ page import="java.sql.*" %>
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
String role = (String) session.getAttribute("role");

if(userName == null || !"RESEARCHER".equals(role)){
    response.sendRedirect("Login_page.jsp");
    return;
}

/* ---------------- FILTER LOGIC ---------------- */
String selectedGoal = request.getParameter("goal");
%>
<!DOCTYPE html>
<html>
<head>
    <title>Researcher Dashboard</title>

    <style>
        html{
            scrollbar-width: none;
            -ms-overflow-style: none;
        }
        body {
            margin: 0;
            font-family: 'Segoe UI', sans-serif;
            background: #f4f6f9;
        }

        .header {
            position: relative;
            background: linear-gradient(90deg, #003366, #0052A5);
            color: white;
            padding: 20px;
            text-align: center;
        }

        /* Logout Button */
        .logout-btn {
            position: absolute;
            right: 30px;
            top: 50%;
            transform: translateY(-50%);
            padding: 8px 18px;
            background: white;
            color: #003366;
            border-radius: 25px;
            border: none;
            font-weight: bold;
            cursor: pointer;
            transition: 0.3s ease;
        }

        .logout-btn:hover {
            background: #ff4d4d;
            color: white;
        }

        .container {
            width: 90%;
            margin: 30px auto;
            background: white;
            padding: 30px;
            border-radius: 12px;
            box-shadow: 0 0 20px rgba(0,0,0,0.1);
        }

        .welcome {
            text-align: right;
            font-weight: bold;
            margin-bottom: 20px;
            color: #003366
        }

        select, button {
            padding: 10px;
            border-radius: 8px;
            border: 1px solid #ccc;
            margin-right: 10px;
        }

        button {
            background: #0052A5;
            color: white;
            font-weight: bold;
            cursor: pointer;
        }

        button:hover {
            background: #003366;
        }

        table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 25px;
        }

        th, td {
            padding: 10px;
            border: 1px solid #ddd;
            text-align: center;
        }

        th {
            background: #003366;
            color: white;
        }

        tr:nth-child(even) {
            background: #f2f6ff;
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
        }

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
        }
        #ai-panel.open { display: flex; }

        .ai-panel-header {
            background: linear-gradient(90deg, #003366, #0052A5);
            color: white;
            padding: 16px;
            display: flex;
            justify-content: space-between;
        }

        .ai-chat-body {
            flex: 1;
            overflow-y: auto;
            padding: 16px;
            display: flex;
            flex-direction: column;
            gap: 10px;
            background: #f8faff;
        }

        .ai-bubble {
            padding: 10px 14px;
            border-radius: 14px;
            font-size: 14px;
            max-width: 90%;
        }

        .ai-bubble.bot {
            background: white;
            border: 1px solid #e1e8ed;
        }

        .ai-bubble.user {
            background: linear-gradient(135deg, #003366, #0052A5);
            color: white;
            align-self: flex-end;
        }

        .ai-bubble.thinking {
            background: white;
            border: 1px solid #e1e8ed;
            font-style: italic;
        }

        .ai-input-row {
            display: flex;
            gap: 8px;
            padding: 12px;
            border-top: 1px solid #e1e8ed;
        }

        #ai-input {
            flex: 1;
            padding: 10px;
            border-radius: 25px;
            border: 1px solid #ccc;
        }

        #ai-send {
            width: 42px;
            height: 42px;
            border-radius: 50%;
            background: #003366;
            color: white;
            border: none;
            cursor: pointer;
        }
    </style>
</head>

<body>

    <div class="header">
        <h2>Researcher SDG Document Portal</h2>

        <form method="get" style="margin:0;">
            <input type="hidden" name="logout" value="true">
            <button type="submit" class="logout-btn">Logout</button>
        </form>
    </div>

<div class="container">

    <div class="welcome">
        Welcome, <%= userName %>
    </div>

    <form method="get">
        <label><strong>Select SDG Goal:</strong></label>
        <select name="goal">
            <option value="">-- All Goals --</option>
            <%
            Connection con1 = null;
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                con1 = DriverManager.getConnection("jdbc:mysql://localhost:3306/sdg", "root", "root");
                PreparedStatement ps1 = con1.prepareStatement("SELECT sdg_name FROM sdg_goals ORDER BY sdg_name");
                ResultSet rs1 = ps1.executeQuery();
                while(rs1.next()){
                    String goal = rs1.getString("sdg_name");
            %>
                <option value="<%= goal %>" <%= goal.equals(selectedGoal) ? "selected" : "" %>>
                    <%= goal %>
                </option>
            <%
                }
                rs1.close(); ps1.close();
            } catch(Exception e){
                out.println("<option disabled>Error loading goals</option>");
            } finally {
                if(con1 != null) try{ con1.close(); } catch(Exception e){}
            }
            %>
        </select>
        <button type="submit">Filter</button>
    </form>

    <h3>Documents</h3>

    <table>
        <tr>
            <th>ID</th>
            <th>Uploaded By</th>
            <th>User Type</th>
            <th>State</th>
            <th>District</th>
            <th>Goal</th>
            <th>Date</th>
            <th>File</th>
        </tr>

        <%
        Connection con2 = null;
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            con2 = DriverManager.getConnection("jdbc:mysql://localhost:3306/sdg", "root", "root");

            PreparedStatement ps2;
            if(selectedGoal != null && !selectedGoal.trim().isEmpty()){
                ps2 = con2.prepareStatement("SELECT * FROM sdg_documents WHERE sdg_goal=? ORDER BY submission_date DESC");
                ps2.setString(1, selectedGoal);
            } else {
                ps2 = con2.prepareStatement("SELECT * FROM sdg_documents ORDER BY submission_date DESC");
            }

            ResultSet rs2 = ps2.executeQuery();
            boolean hasData = false;

            while(rs2.next()){
                hasData = true;
        %>
        <tr>
            <td><%= rs2.getInt("id") %></td>
            <td><%= rs2.getString("uploaded_by") %></td>
            <td><%= rs2.getString("user_type") %></td>
            <td><%= rs2.getString("state") %></td>
            <td><%= rs2.getString("district") %></td>
            <td><%= rs2.getString("sdg_goal") %></td>
            <td><%= rs2.getDate("submission_date") %></td>
            <td><%= rs2.getString("file_name") %></td>
        </tr>
        <%
            }

            if(!hasData){
                out.println("<tr><td colspan='8' style='color:gray;'>No documents found.</td></tr>");
            }

            rs2.close(); ps2.close();
        } catch(Exception e){
            out.println("<tr><td colspan='8' style='color:red;'>Error loading documents</td></tr>");
        } finally {
            if(con2 != null) try{ con2.close(); } catch(Exception e){}
        }
        %>
    </table>

</div>

<!-- AI Floating Button -->
<button id="ai-fab" onclick="toggleAI()">🤖</button>

<!-- AI Panel -->
<div id="ai-panel">
    <div class="ai-panel-header">
        <strong>🤖 SDG AI Assistant</strong>
        <button onclick="toggleAI()">✕</button>
    </div>
    <div class="ai-chat-body" id="ai-chat-body">
        <div class="ai-bubble bot">
            👋 Hello <strong><%= userName %></strong>!<br>
            Ask me anything about SDG goals or documents.
        </div>
    </div>
    <div class="ai-input-row">
        <input type="text" id="ai-input" placeholder="Ask something..."
               onkeydown="if(event.key==='Enter') sendAI()">
        <button id="ai-send" onclick="sendAI()">➤</button>
    </div>
</div>

<script>
function toggleAI(){
    document.getElementById("ai-panel").classList.toggle("open");
}

function sendAI(){
    var input = document.getElementById("ai-input");
    var text = input.value.trim();
    if(!text) return;

    var body = document.getElementById("ai-chat-body");
    body.innerHTML += "<div class='ai-bubble user'>" + text + "</div>";
    input.value = "";

    body.innerHTML += "<div class='ai-bubble bot'>This is a placeholder AI response for: <b>"+ text +"</b></div>";
    body.scrollTop = body.scrollHeight;
}
</script>

</body>
</html>