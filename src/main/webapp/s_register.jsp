<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
  <head>
    <meta charset="UTF-8" />
    <title>Student Registration Status</title>
    <style>
      .bottom-center {
        position: fixed;
        bottom: 20px;
        left: 50%;
        transform: translateX(-50%);
        color: red;
        font-weight: bold;
      }
    </style>
  </head>
  <body>
    <%
      String data = (String) request.getAttribute("msg");
      if ("success".equals(data)) {
    %>
      <div class="bottom-center" style="color: green;">
        Registration successful! Enter your credentials.
      </div>
    <%
      } else {
    %>
      <div class="bottom-center">
        Registration failed. Please try again!
      </div>
    <%
      }
    %>

    <%@ include file="s_register.html" %>
  </body>
</html>
