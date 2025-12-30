<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
  <head>
    <meta charset="UTF-8" />
    <title>Student Login</title>
    <style>
      .bottom-center {
        position: fixed;
        bottom: 20px;
        left: 50%;
        transform: translateX(-50%);
        font-weight: bold;
      }
    </style>
  </head>
  <body>
    <%
      String data = (String) request.getAttribute("msg");
      if (data != null) {
        if (data.contains("successfully")) {
    %>
      <div class="bottom-center" style="color: green;">
        <%= data %>
      </div>
    <%
        } else {
    %>
      <div class="bottom-center" style="color: red;">
        <%= data %>
      </div>
    <%
        }
      }
    %>

    <%@ include file="s_login.html" %>
  </body>
</html>
