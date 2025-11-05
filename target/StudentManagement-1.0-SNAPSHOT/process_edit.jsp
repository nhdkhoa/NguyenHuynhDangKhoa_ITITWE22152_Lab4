<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
 // Lấy dữ liệu từ form (edit_student.jsp)
 String idParam = request.getParameter("id");
 String fullName = request.getParameter("full_name");
 String email = request.getParameter("email");
 String major = request.getParameter("major");

 int studentId = 0;

 Connection conn = null;
 PreparedStatement pstmt = null;

 try {
 studentId = Integer.parseInt(idParam);

 // Validation
 if (fullName == null || fullName.trim().isEmpty()) {
 response.sendRedirect("edit_student.jsp?id=" + studentId + "&error=Full Name is required!");
 return;
 }

 Class.forName("com.mysql.cj.jdbc.Driver");

 conn = DriverManager.getConnection(
 "jdbc:mysql://localhost:3306/student_management",
 "root",
 "Kiran2k4@"
 );

 String sql = "UPDATE students SET full_name = ?, email = ?, major = ? WHERE id = ?";

 pstmt = conn.prepareStatement(sql);
 pstmt.setString(1, fullName);
 pstmt.setString(2, email);
 pstmt.setString(3, major);
 pstmt.setInt(4, studentId);

 int rowsAffected = pstmt.executeUpdate();

 if (rowsAffected > 0) {
 // Update thành công
 response.sendRedirect("list_students.jsp?message=Student updated successfully!");
 } else {
 // Update thất bại
 response.sendRedirect("edit_student.jsp?id=" + studentId + "&error=Failed to update student!");
 }

 } catch (NumberFormatException e) {
 response.sendRedirect("list_students.jsp?error=Invalid student ID!");
 e.printStackTrace();
 } catch (ClassNotFoundException e) {
 response.sendRedirect("edit_student.jsp?id=" + studentId + "&error=JDBC Driver not found!");
 e.printStackTrace();
 } catch (SQLException e) {
 response.sendRedirect("edit_student.jsp?id=" + studentId + "&error=Database error: " + e.getMessage());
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