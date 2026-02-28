<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SDG-17 India.gov</title>
    <style>
        body {
            margin: 0;
            font-family: 'Segoe UI', Roboto, Helvetica, Arial, sans-serif;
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
            width: 500px;
            padding: 60px 40px;
            border-radius: 24px;
            text-align: center;
            backdrop-filter: blur(15px);
            background: rgba(255, 255, 255, 0.1); 
            border: 1px solid rgba(255, 255, 255, 0.2);
            box-shadow: 0 20px 40px rgba(0, 0, 0, 0.4);
        }

        .displaybox h1 {
            color: rgb(248, 245, 245);
            font-size: 48px;
            margin-bottom: 15px;
            letter-spacing: 2px;
            text-transform: uppercase;
        }

        .displaybox p {
            color: black; 
            margin-bottom: 40px;
            font-size: 18px;
            line-height: 1.6;
        }

        .buttons {
            display: flex;
            justify-content: center;
            gap: 20px;
        }

        .btn {
            padding: 12px 40px;
            font-size: 16px;
            border: 2px solid white;
            border-radius: 50px;
            color: white;
            background: transparent;
            font-weight: bold;
            cursor: pointer;
            transition: all 0.3s ease;
            text-decoration: none;
            display: inline-block;
        }

        .btn:hover {
            box-shadow: 0 5px 15px rgba(0, 0, 0, 0.3);
            background: #FFD700;
            border-color: #FFD700;
            color: black;
        }
    </style>
</head>
    <body>
        <div class="displaybox">
            <h1>SDG 17 INDIA</h1>
            <p>Open Data Integration Platform for India's Sustainable Development Goals.</p>

            <div class="buttons">
                <a href="Register_page.jsp" class="btn">Signup</a>
                <a href="Login_page.jsp" class="btn btn-login">Login</a>
            </div>
        </div>
    </body>
</html>