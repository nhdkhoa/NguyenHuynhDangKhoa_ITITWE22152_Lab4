<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
 // B1: Lấy ID từ URL
 String idParam = request.getParameter("id");
 if (idParam == null || idParam.trim().isEmpty()) {
 response.sendRedirect("list_students.jsp?error=No student ID provided!");
 return;
 }

 int studentId = Integer.parseInt(idParam);

 Connection conn = null;
 PreparedStatement pstmt = null;
 ResultSet rs = null;

 String studentCode = "";
 String fullName = "";
 String email = "";
 String major = "";

 try {
 Class.forName("com.mysql.cj.jdbc.Driver");

 conn = DriverManager.getConnection(
 "jdbc:mysql://localhost:3306/student_management",
 "root",
 "Kiran2k4@"
 );

 // B2: Truy vấn sinh viên theo ID
 String sql = "SELECT * FROM students WHERE id = ?";
 pstmt = conn.prepareStatement(sql);
 pstmt.setInt(1, studentId);
 rs = pstmt.executeQuery();

 if (rs.next()) {
 // B3: Lấy dữ liệu cũ
 studentCode = rs.getString("student_code");
 fullName = rs.getString("full_name");
 email = rs.getString("email");
 major = rs.getString("major");
 } else {
 response.sendRedirect("list_students.jsp?error=Student not found!");
 return;
 }

 } catch (Exception e) {
 response.sendRedirect("list_students.jsp?error=Database error: " + e.getMessage());
 e.printStackTrace();
 return; // Quan trọng
 } finally {
 // Đóng ngay rs và pstmt, nhưng giữ conn để dùng ở trang
 // Thực ra nên đóng hết, nhưng code sample này để vậy
 // Tối ưu: đóng hết ở đây và mở lại ở process
 }
 // Giữ các biến (studentCode, fullName...) để đổ vào form
%>
<!DOCTYPE html>
<html>
<head>
 <meta charset="UTF-8">
 <title>Edit Student</title>
 
 <script>
  function submitFormOnce(f){
    var btn=f.querySelector('button[type="submit"]');
    if(btn){ btn.disabled=true; btn.textContent='Processing...'; }
    return true;
  }
  window.addEventListener('DOMContentLoaded', function(){
    setTimeout(function(){
      var el=document.querySelector('.error'); if(el) el.style.display='none';
    },3000);
  });
</script>

 <style>
 /* Copy CSS từ add_student.jsp và dán vào đây */
 body {
 font-family: Arial, sans-serif;
 margin: 20px;
 background-color: #f5f5f5;
 }
 .container {
 max-width: 600px;
 margin: 50px auto;
 background-color: white;
 padding: 30px;
 border-radius: 10px;
 box-shadow: 0 2px 10px rgba(0,0,0,0.1);
 }
 h2 { color: #333; margin-bottom: 30px; }
 .form-group { margin-bottom: 20px; }
 label {
 display: block;
 margin-bottom: 5px;
 font-weight: bold;
 color: #555;
 }
 input[type="text"], input[type="email"] {
 width: 100%;
 padding: 10px;
 border: 1px solid #ddd;
 border-radius: 5px;
 box-sizing: border-box;
 }
 input[readonly] { background-color: #eee; }
 .btn-submit {
 background-color: #007bff; /* Blue for update */
 color: white;
 padding: 12px 30px;
 border: none;
 border-radius: 5px;
 cursor: pointer;
 margin-right: 10px;
 }
 .btn-cancel {
 background-color: #6c757d;
 color: white;
 padding: 12px 30px;
 text-decoration: none;
 display: inline-block;
 border-radius: 5px;
 }
 .error {
 background-color: #f8d7da;
 color: #721c24;
 padding: 10px;
 border-radius: 5px;
 margin-bottom: 20px;
 }
 .required { color: red; }
 </style>
</head>
<body>
 <div class="container">
 <h2>✏️ Edit Student</h2>

 <% if (request.getParameter("error") != null) { %>
 <div class="error">
 <%= request.getParameter("error") %>
 </div>
 <% } %>

 <form action="process_edit.jsp" method="POST" onsubmit="return submitFormOnce(this)">


 <%-- Thêm ID vào form (nhưng ẩn đi) --%>
 <input type="hidden" name="id" value="<%= studentId %>">

 <div class="form-group">
 <label for="student_code">Student Code</label>
 <%-- value="<%= studentCode %>" để đổ dữ liệu cũ vào --%>
 <input type="text" id="student_code" name="student_code" 
 value="<%= studentCode %>" readonly>
 </div>

 <div class="form-group">
 <label for="full_name">Full Name <span class="required">*</span></label>
 <input type="text" id="full_name" name="full_name" 
 value="<%= fullName %>" required>
 </div>

 <div class="form-group">
 <label for="email">Email</label>
 <input type="email" id="email" name="email" 
 value="<%= email != null ? email : "" %>">
 </div>

 <div class="form-group">
 <label for="major">Major</label>
 <input type="text" id="major" name="major" 
 value="<%= major != null ? major : "" %>">
 </div>

 <button type="submit" class="btn-submit">💾 Update Student</button>
 <a href="list_students.jsp" class="btn-cancel">Cancel</a>
 </form>
 </div>
</body>
</html>
<%
 // Đóng resource ở cuối trang
 try {
 if (rs != null) rs.close();
 if (pstmt != null) pstmt.close();
 if (conn != null) conn.close();
 } catch (SQLException e) {
 e.printStackTrace();
 }
%>