<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
 // Lấy ID từ URL
 String idParam = request.getParameter("id");

 Connection conn = null;
 PreparedStatement pstmt = null;

 try {
 if (idParam == null || idParam.trim().isEmpty()) {
 response.sendRedirect("list_students.jsp?error=No student ID provided for deletion!");
 return;
 }

 int studentId = Integer.parseInt(idParam);

 Class.forName("com.mysql.cj.jdbc.Driver");

 conn = DriverManager.getConnection(
 "jdbc:mysql://localhost:3306/student_management",
 "root",
 "Kiran2k4@"
 );

 String sql = "DELETE FROM students WHERE id = ?";

 pstmt = conn.prepareStatement(sql);
 pstmt.setInt(1, studentId);

 int rowsAffected = pstmt.executeUpdate();

 if (rowsAffected > 0) {
 // Xóa thành công
 response.sendRedirect("list_students.jsp?message=Student deleted successfully!");
 } else {
 // Xóa thất bại (ví dụ ID không tồn tại)
 response.sendRedirect("list_students.jsp?error=Student not found or failed to delete!");
 }

 } catch (NumberFormatException e) {
 response.sendRedirect("list_students.jsp?error=Invalid student ID!");
 e.printStackTrace();
 } catch (ClassNotFoundException e) {
 response.sendRedirect("list_students.jsp?error=JDBC Driver not found!");
 e.printStackTrace();
 } catch (SQLException e) {
 response.sendRedirect("list_students.jsp?error=Database error: " + e.getMessage());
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