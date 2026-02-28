<%@ page import="java.sql.*" %>

<%
String email = request.getParameter("email");
String password = request.getParameter("password");
String role = request.getParameter("role");

String message = "";

if(email != null && password != null && role != null) {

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

        if(role.equals("MOI")) {

            ps = con.prepareStatement(
                "SELECT * FROM ministry_table WHERE email=? AND password=?"
            );
            ps.setString(1, email);
            ps.setString(2, password);
            rs = ps.executeQuery();

            if(rs.next()) {
                session.setAttribute("name", rs.getString("ministry_name"));
                session.setAttribute("role", "MOI");
                response.sendRedirect("ministry_dashboard.jsp");
                return;
            } else {
                message = "Invalid Ministry Credentials!";
            }

        } else if(role.equals("CIVIL")) {

            ps = con.prepareStatement(
                "SELECT * FROM civil_table WHERE email=? AND password=?"
            );
            ps.setString(1, email);
            ps.setString(2, password);
            rs = ps.executeQuery();

            if(rs.next()) {
                session.setAttribute("name", rs.getString("ngo_name"));
                session.setAttribute("role", "CIVIL");
                response.sendRedirect("civil_dashboard.jsp");
                return;
            } else {
                message = "Invalid Civil Credentials!";
            }

        } else if(role.equals("RESEARCHER")) {

            ps = con.prepareStatement(
                "SELECT * FROM researcher_table WHERE email=? AND password=?"
            );
            ps.setString(1, email);
            ps.setString(2, password);
            rs = ps.executeQuery();

            if(rs.next()) {
                session.setAttribute("name", rs.getString("researcher_name"));
                session.setAttribute("role", "RESEARCHER");
                response.sendRedirect("researcher_dashboard.jsp");
                return;
            } else {
                message = "Invalid Researcher Credentials!";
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
    <title>Login - SDG 17 India</title>

    <style>
body {
    margin: 0;
    font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
    background-image: url("pic1.jpg");
    background-size: cover;
    background-position: center;
    display: flex;
    justify-content: center;
    align-items: center;
    height: 100vh;
    color: white;
}

.displaybox {
    width: 380px; 
    padding: 40px;
    border-radius: 24px;
    backdrop-filter: blur(20px);
    background: rgba(255, 255, 255, 0.1);
    border: 1px solid rgba(255, 255, 255, 0.2);
    box-shadow: 0 15px 35px rgba(0, 0, 0, 0.5);
    text-align: center;
}

.displaybox h2 {
    font-size: 32px;
    margin-bottom: 8px;
}

.displaybox p {
    color: #ddd;
    margin-bottom: 25px;
    font-size: 15px;
}

.inputbox {
    margin-bottom: 20px;
    text-align: left;
}

.inputbox label {
    display: block;
    font-size: 14px;
    margin-bottom: 8px;
    font-weight: 600;
}

.inputbox input, .dropdown {
    width: 100%;
    padding: 12px;
    box-sizing: border-box;
    border: 1px solid rgba(255, 255, 255, 0.3);
    border-radius: 8px;
    background: rgba(255, 255, 255, 0.9);
    font-size: 14px;
}

.loginbtn {
    width: 100%;
    padding: 12px;
    margin: 10px 0;
    font-size: 16px;
    border: none;
    border-radius: 8px;
    background: #0052A5;
    color: white;
    font-weight: bold;
    cursor: pointer;
    transition: 0.3s;
}

.loginbtn:hover {
    background: #FFD700;
    color: #333;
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
        <h2>Login</h2>
        <p>Login to acess portal.</p>

        <% if(message != null && !message.isEmpty()) { %>
            <p style="margin-top:10px; font-weight:bold; color:red;">
                <%= message %>
            </p>
        <% } %>

        <form action="Login_page.jsp" method="post">
            <div class="inputbox">
                <label>Email</label>
                <input type="email" name="email" placeholder="Enter your email" required>
            </div>

            <div class="inputbox">
                <label>Password</label>
                <input type="password" name="password" placeholder="Enter your password" required>
            </div>

            <div class="inputbox">
                <label>Role</label>
                <select class="dropdown" name="role" required>
                    <option value="MOI">MOI (Ministry Of India)</option>
                    <option value="CIVIL">Civil Society (NGOs Organization etc.)</option>
                    <option value="RESEARCHER">Researcher</option>
                </select>
            </div>

            <button type="submit" class="loginbtn">Login</button>

            <div class="navigate">
                <p>Dont have an account? <a href="Register_page.jsp">Signup</a></p>
            </div>
        </form>
    </div>

</body>
</html>