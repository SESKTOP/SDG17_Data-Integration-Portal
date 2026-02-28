<%@ page import="java.sql.*,java.io.*" %>
<%@ page contentType="text/html;charset=UTF-8" %>

<%
    // ── LOGOUT LOGIC ──
    if (request.getParameter("logout") != null) {
        session.invalidate();
        response.sendRedirect("Login_page.jsp");
        return;
    }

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
            con = DriverManager.getConnection("jdbc:mysql://localhost:3306/sdg", "root", "root");

            PreparedStatement ps = con.prepareStatement(
                "INSERT INTO sdg_documents(uploaded_by,user_type,state,district,sdg_goal,submission_date,file_name,file_path) VALUES(?,?,?,?,?,?,?,?)"
            );
            ps.setString(1, uploadedBy);
            ps.setString(2, userType);
            ps.setString(3, state);
            ps.setString(4, district);
            ps.setString(5, goal);
            ps.setDate(6, java.sql.Date.valueOf(submissionDate));
            ps.setString(7, documentName != null && !documentName.trim().isEmpty() ? documentName : "manual_upload.pdf");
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
    <title>Civil Dashboard - SDG Portal</title>
    <style>
        html { scrollbar-width: none; -ms-overflow-style: none; }
        * { box-sizing: border-box; }
        body {
            margin: 0;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #f4f6f9 0%, #e9ecef 100%);
            min-height: 100vh;
        }
        .header {
            background: linear-gradient(90deg, #003366, #0052A5);
            color: white;
            padding: 20px 40px;
            box-shadow: 0 4px 12px rgba(0,51,102,0.3);
        }
        .header-content {
            display: flex;
            justify-content: space-between;
            align-items: center;
            max-width: 1200px;
            margin: 0 auto;
        }
        .header-title h1 { margin: 0; font-size: 24px; }
        .header-title p { margin: 5px 0 0; opacity: 0.9; font-size: 14px; }
        
        .logout-btn {
            background: rgba(255, 255, 255, 0.15);
            color: white;
            padding: 10px 20px;
            text-decoration: none;
            border-radius: 8px;
            font-weight: 600;
            transition: all 0.3s;
            border: 1px solid rgba(255, 255, 255, 0.3);
            display: inline-flex;
            align-items: center;
            gap: 8px;
        }
        .logout-btn:hover {
            background: #e74c3c;
            border-color: #c0392b;
            transform: translateY(-2px);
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
        label { font-weight: 600; margin-bottom: 8px; display: block; color: #2c3e50; }
        select, input[type="date"], input[type="text"] {
            width: 100%; padding: 12px 15px; border: 2px solid #e1e8ed;
            border-radius: 10px; font-size: 16px; transition: 0.3s;
        }
        select:focus, input:focus { outline: none; border-color: #003366; box-shadow: 0 0 0 3px rgba(0,51,102,0.1); }
        
        button[type="submit"] {
            width: 100%; padding: 15px; background: linear-gradient(90deg, #003366, #0052A5);
            color: white; border: none; border-radius: 10px; font-size: 18px;
            font-weight: 600; cursor: pointer; transition: all 0.3s;
        }
        button[type="submit"]:hover { transform: translateY(-2px); box-shadow: 0 8px 25px rgba(0,51,102,0.3); }

        table { width: 100%; border-collapse: collapse; margin-top: 30px; border-radius: 10px; overflow: hidden; box-shadow: 0 5px 20px rgba(0,0,0,0.08); }
        th, td { padding: 15px 12px; text-align: center; border-bottom: 1px solid #e1e8ed; }
        th { background: linear-gradient(90deg, #003366, #0052A5); color: white; text-transform: uppercase; font-size: 14px; }
        tr:hover { background: #f8f9ff; }

        .welcome { text-align: right; padding: 10px 0; color: #003366; font-weight: 700; font-size: 18px; margin-bottom: 25px; }
        .msg-success { background: #d4edda; color: #155724; padding: 15px; border-radius: 12px; margin-bottom: 25px; border-left: 5px solid #28a745; }
        .msg-error { background: #f8d7da; color: #721c24; padding: 15px; border-radius: 12px; margin-bottom: 25px; border-left: 5px solid #dc3545; }

        /* AI FAB STYLES */
        #ai-fab-wrap { position: fixed; bottom: 35px; right: 35px; z-index: 1000; }
        #ai-fab {
            width: 62px; height: 62px; border-radius: 50%; background: linear-gradient(135deg, #003366, #0052A5);
            color: white; font-size: 28px; border: none; cursor: pointer; box-shadow: 0 6px 25px rgba(0,51,102,0.4);
            display: flex; align-items: center; justify-content: center; transition: 0.3s;
        }
        #ai-fab:hover { transform: scale(1.1); }
        #ai-panel {
            position: fixed; bottom: 110px; right: 35px; width: 370px; height: 500px;
            background: white; border-radius: 20px; box-shadow: 0 20px 60px rgba(0,0,0,0.2);
            display: none; flex-direction: column; z-index: 999; overflow: hidden;
        }
        #ai-panel.open { display: flex; }
        .ai-panel-header { background: #003366; color: white; padding: 15px; display: flex; justify-content: space-between; align-items: center; }
        .ai-chat-body { flex: 1; overflow-y: auto; padding: 15px; background: #f8faff; display: flex; flex-direction: column; gap: 10px; }
        .ai-bubble { padding: 10px 14px; border-radius: 14px; font-size: 14px; max-width: 85%; }
        .ai-bubble.bot { background: white; border: 1px solid #ddd; align-self: flex-start; }
        .ai-bubble.user { background: #0052A5; color: white; align-self: flex-end; }
        .ai-input-row { display: flex; padding: 10px; border-top: 1px solid #eee; gap: 10px; }
        #ai-input { flex: 1; border: 1px solid #ddd; border-radius: 20px; padding: 8px 15px; outline: none; }
        #ai-send { background: #003366; color: white; border: none; width: 40px; height: 40px; border-radius: 50%; cursor: pointer; }
    </style>
</head>
<body>

<div class="header">
    <div class="header-content">
        <div class="header-title">
            <h1>🏛️ Civil Society SDG Portal</h1>
            <p>Sustainable Development Goals - India Repository</p>
        </div>
        <a href="?logout=true" class="logout-btn">Logout</a>
    </div>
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
            <input type="text" name="uploaded_by" placeholder="Enter Name" required>
        </div>
        <div class="form-group">
            <label>👥 User Type</label>
            <select name="user_type" required>
                <option value="NGO">NGO</option>
                <option value="Ministry">Ministry</option>
            </select>
        </div>
        <div class="form-group">
            <label>🌍 State</label>
            <select name="state" required>
                <option>Maharashtra</option>
                <option>Karnataka</option>
                <option>Delhi</option>
            </select>
        </div>
        <div class="form-group">
            <label>🏘️ District</label>
            <input type="text" name="district" placeholder="Enter District" required>
        </div>
        <div class="form-group">
            <label>🎯 SDG Goal</label>
            <select name="sdg_goal" required>
                <option>No Poverty</option>
                <option>Quality Education</option>
                <option>Climate Action</option>
                <option>Clean Water & Sanitation</option>
            </select>
        </div>
        <div class="form-group">
            <label>📅 Submission Date</label>
            <input type="date" name="submission_date" required>
        </div>
        <div class="form-group">
            <label>📄 Document Name</label>
            <input type="text" name="document_name" placeholder="Report_Name.pdf" required>
        </div>
        <button type="submit">🚀 Upload Document</button>
    </form>

    <hr style="margin: 40px 0; border: none; height: 1px; background: #eee;">
    <h3>📊 Recent Uploads</h3>

    <table>
        <tr>
            <th>ID</th><th>Uploaded By</th><th>State</th><th>Goal</th><th>Date</th><th>File</th>
        </tr>
        <%
        Connection con3 = null;
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            con3 = DriverManager.getConnection("jdbc:mysql://localhost:3306/sdg","root","root");
            PreparedStatement ps3 = con3.prepareStatement("SELECT * FROM sdg_documents ORDER BY id DESC LIMIT 10");
            ResultSet rs3 = ps3.executeQuery();
            while (rs3.next()) {
        %>
        <tr>
            <td>#<%= rs3.getInt("id") %></td>
            <td><%= rs3.getString("uploaded_by") %></td>
            <td><%= rs3.getString("state") %></td>
            <td><%= rs3.getString("sdg_goal") %></td>
            <td><%= rs3.getDate("submission_date") %></td>
            <td><%= rs3.getString("file_name") %></td>
        </tr>
        <%
            }
            rs3.close(); ps3.close();
        } catch (Exception e) {
            out.println("<tr><td colspan='6'>Error loading data</td></tr>");
        } finally {
            if (con3 != null) try { con3.close(); } catch (Exception e) {}
        }
        %>
    </table>
</div>

<div id="ai-fab-wrap">
    <button id="ai-fab" onclick="toggleAI()">🤖</button>
</div>

<div id="ai-panel">
    <div class="ai-panel-header">
        <strong>SDG AI Assistant</strong>
        <button onclick="toggleAI()" style="background:none; border:none; color:white; cursor:pointer;">✕</button>
    </div>
    <div class="ai-chat-body" id="ai-chat-body">
        <div class="ai-bubble bot">Hello <%= userName %>, how can I help you today?</div>
    </div>
    <div class="ai-input-row">
        <input type="text" id="ai-input" placeholder="Type here...">
        <button id="ai-send" onclick="sendAI()">➤</button>
    </div>
</div>

<script>
    function toggleAI() {
        var p = document.getElementById("ai-panel");
        p.style.display = (p.style.display === "flex") ? "none" : "flex";
    }

    function sendAI() {
        var input = document.getElementById("ai-input");
        var body = document.getElementById("ai-chat-body");
        if(!input.value) return;
        
        body.innerHTML += "<div class='ai-bubble user'>" + input.value + "</div>";
        var userText = input.value.toLowerCase();
        input.value = "";
        
        setTimeout(() => {
            let response = "I'm analyzing the SDG trends for you. Could you specify a goal number?";
            if(userText.includes("hello")) response = "Hi there! Ready to assist with SDG documentation.";
            body.innerHTML += "<div class='ai-bubble bot'>" + response + "</div>";
            body.scrollTop = body.scrollHeight;
        }, 800);
    }
</script>

</body>
</html>