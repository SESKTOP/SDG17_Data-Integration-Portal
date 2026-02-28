<%@ page import="java.sql.*" %>

<%
String message = "";

String fullname = request.getParameter("fullname");
String email = request.getParameter("email");
String password = request.getParameter("password");
String role = request.getParameter("role");

if(fullname != null && email != null && password != null && role != null) {

    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        con = DriverManager.getConnection(
            "jdbc:mysql://localhost:3306/sdg",
            "root",
            "root"
        );

        String tableName = "";
        String nameColumn = "";

        if(role.equals("CIVIL")) {
            tableName = "civil_table";
            nameColumn = "ngo_name";
        } else if(role.equals("RESEARCHER")) {
            tableName = "researcher_table";
            nameColumn = "researcher_name";
        }

        String checkQuery = "SELECT * FROM " + tableName + " WHERE email=?";
        ps = con.prepareStatement(checkQuery);
        ps.setString(1, email);
        rs = ps.executeQuery();

        if(rs.next()) {
            message = "Email already registered!";
        } else {

            rs.close();
            ps.close();

            String insertQuery = "INSERT INTO " + tableName +
                                 "(" + nameColumn + ", email, password) VALUES(?,?,?)";

            ps = con.prepareStatement(insertQuery);
            ps.setString(1, fullname);
            ps.setString(2, email);
            ps.setString(3, password);

            int i = ps.executeUpdate();

            if(i > 0) {
                response.sendRedirect("Login_page.jsp");
                return;
            } else {
                message = "Registration failed!";
            }
        }

    } catch(Exception e) {
        message = "Something went wrong!";
    } finally {
        try { if(rs != null) rs.close(); } catch(Exception e){}
        try { if(ps != null) ps.close(); } catch(Exception e){}
        try { if(con != null) con.close(); } catch(Exception e){}
    }
}
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Register - SDG 17 India</title>
    <style>
        html{
            scrollbar-width: none;
            -ms-overflow-style: none;       
        }
        body {
            margin: 0;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background-image: url("pic1.jpg");
            background-size: cover;
            background-position: center;
            background-attachment: fixed;
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 100vh;
            color: white;
        }

        .displaybox {
            width: 420px; 
            padding: 30px;
            margin: 20px;
            border-radius: 24px;
            backdrop-filter: blur(20px);
            background: rgba(255, 255, 255, 0.1); /* The clean glass look */
            border: 1px solid rgba(255, 255, 255, 0.2);
            box-shadow: 0 15px 35px rgba(0, 0, 0, 0.5);
            text-align: center;
        }

        .displaybox h2 {
            color: #E0F2FE; /* Original Icy Blue */
            font-size: 32px;
            margin-top: 0;
            margin-bottom: 8px;
        }

        .displaybox p {
            color: #BAE6FD; /* Original soft blue subtext */
            margin-bottom: 30px;
            font-size: 15px;
        }

        .inputbox {
            margin-bottom: 18px;
            text-align: left;
        }

        .inputbox label {
            display: block;
            font-size: 14px;
            color: #E0F2FE;
            margin-bottom: 6px;
            font-weight: 600;
        }

        .inputbox input {
            width: 100%;
            padding: 12px;
            box-sizing: border-box; /* Ensures padding doesn't break layout */
            border: 1px solid rgba(255, 255, 255, 0.3);
            border-radius: 10px;
            background: rgba(255, 255, 255, 0.9);
            font-size: 14px;
            color: #333;
            outline: none;
        }

        /* Focus state for better accessibility */
        .inputbox input:focus {
            border-color: #38BDF8;
            box-shadow: 0 0 8px rgba(56, 189, 248, 0.4);
        }

        .registerbtn {
            width: 100%;
            padding: 14px;
            margin-top: 10px;
            font-size: 16px;
            border: none;
            border-radius: 50px; /* Rounded button from initial theme */
            background: #0052A5;
            color: white;
            font-weight: bold;
            cursor: pointer;
            transition: 0.3s;
        }

        .registerbtn:hover {
            transform: scale(1.02);
            background: #FFD700; /* Original Gold hover from first code */
            color: black;
        }

        .navigate {
            margin-top: 25px;
            font-size: 14px;
            color: #BAE6FD;
        }

        .navigate a {
            color: #FFD700;
            text-decoration: none;
            font-weight: bold;
        }
    </style>
</head>
<body>

    <div class="displaybox">
        <h2>Register</h2>
        <p>Create an account to access the portal.</p>
        <% if(message != null && !message.isEmpty()) { %>
            <p style="margin-top:10px; font-weight:bold; color:red;">
                <%= message %>
            </p>
        <% } %>
        <form action="Register_page.jsp" method="post">
            <div class="inputbox">
                <label>Full Name</label>
                <input type="text" name="fullname" placeholder="Enter your full name" required>
            </div>

            <div class="inputbox">
                <label>Email ID</label>
                <input type="email" name="email" placeholder="name@example.com" required>
            </div>

            <div class="inputbox">
                <label>Organization</label>
                <input type="text" name="org" placeholder="Enter your organization" required>
            </div>

            <div class="inputbox">
                <label>Telephone No.</label>
                <input type="tel" name="tel" placeholder="+91 00000 00000" required>
            </div>
            
            <div class="inputbox">
                <label>Role</label>
                <select name="role" required style="width:100%; padding:12px; border-radius:10px;">
                    <option value="CIVIL">Civil Society</option>
                    <option value="RESEARCHER">Researcher</option>
                </select>
            </div>

            <div class="inputbox">
                <label>Password</label>
                <input type="password" name="password" placeholder="Create a password" required>
            </div>

            <button type="submit" class="registerbtn">Sign Up</button>
            
            <div class="navigate">
                Already have an account? <a href="Login_page.jsp">Login</a>
            </div>
        </form>
    </div>

</body>
</html>