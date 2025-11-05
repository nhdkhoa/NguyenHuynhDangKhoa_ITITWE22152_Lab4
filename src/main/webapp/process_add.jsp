<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
 // Lấy dữ liệu từ form (add_student.jsp)
 String studentCode = request.getParameter("student_code");
 String fullName = request.getParameter("full_name");
 String email = request.getParameter("email");
 String major = request.getParameter("major");

 Connection conn = null;
 PreparedStatement pstmt = null;

 try {
 // Validation đơn giản
 if (studentCode == null || studentCode.trim().isEmpty() ||
 fullName == null || fullName.trim().isEmpty()) {
 response.sendRedirect("add_student.jsp?error=Required fields are missing!");
 return;
 }

 Class.forName("com.mysql.cj.jdbc.Driver");

 conn = DriverManager.getConnection(
 "jdbc:mysql://localhost:3306/student_management",
 "root",
 "Kiran2k4@"
 );

 String sql = "INSERT INTO students (student_code, full_name, email, major) VALUES (?, ?, ?, ?)";

 pstmt = conn.prepareStatement(sql);
 pstmt.setString(1, studentCode);
 pstmt.setString(2, fullName);
 pstmt.setString(3, email);
 pstmt.setString(4, major);

 int rowsAffected = pstmt.executeUpdate();

 if (rowsAffected > 0) {
 // Thêm thành công, chuyển hướng về trang list với thông báo
 response.sendRedirect("list_students.jsp?message=Student added successfully!");
 } else {
 // Thêm thất bại
 response.sendRedirect("add_student.jsp?error=Failed to add student!");
 }

 } catch (ClassNotFoundException e) {
 response.sendRedirect("add_student.jsp?error=JDBC Driver not found!");
 e.printStackTrace();
 } catch (SQLException e) {
 // Xử lý lỗi trùng mã sinh viên (UNIQUE constraint)
 if (e.getErrorCode() == 1062) { // 1062 = Duplicate entry
 response.sendRedirect("add_student.jsp?error=Student code already exists!");
 } else {
 response.sendRedirect("add_student.jsp?error=Database error: " + e.getMessage());
 }
 e.printStackTrace();
 } finally {
 try {
 if (pstmt != null) pstmt.close();
 if (conn != null) conn.close();
 } catch (SQLException e) {
 e.printStackTrace();
 }
 }
%>