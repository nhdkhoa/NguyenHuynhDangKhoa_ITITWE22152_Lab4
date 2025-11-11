<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*,java.sql.Types"%>
<%
request.setCharacterEncoding("UTF-8");

// Lấy dữ liệu từ form (edit_student.jsp)
String idParam  = request.getParameter("id");
String fullName = request.getParameter("full_name");
String email    = request.getParameter("email");
String major    = request.getParameter("major");

int studentId;

try {
    studentId = Integer.parseInt(idParam);
} catch (Exception ex) {
    response.sendRedirect("list_students.jsp?error=Invalid student ID!");
    return;
}

// --- Validation ---
if (fullName == null || fullName.trim().isEmpty()) {
    response.sendRedirect("edit_student.jsp?id=" + studentId + "&error=Full Name is required!");
    return;
}
if (email != null && !email.trim().isEmpty()) {
    if (!email.matches("^[A-Za-z0-9+_.-]+@(.+)$")) {
        response.sendRedirect("edit_student.jsp?id=" + studentId + "&error=Invalid email format");
        return;
    }
}

Connection conn = null;
PreparedStatement pstmt = null;

try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    conn = DriverManager.getConnection(
        "jdbc:mysql://localhost:3306/student_management", "root", "Kiran2k4@"
    );

    String sql = "UPDATE students SET full_name = ?, email = ?, major = ? WHERE id = ?";
    pstmt = conn.prepareStatement(sql);

    pstmt.setString(1, fullName.trim());
    if (email == null || email.trim().isEmpty()) {
        pstmt.setNull(2, Types.VARCHAR);
    } else {
        pstmt.setString(2, email.trim());
    }
    if (major == null || major.trim().isEmpty()) {
        pstmt.setNull(3, Types.VARCHAR);
    } else {
        pstmt.setString(3, major.trim());
    }
    pstmt.setInt(4, studentId);

    int rows = pstmt.executeUpdate();
    if (rows > 0) {
        response.sendRedirect("list_students.jsp?message=Student updated successfully!");
    } else {
        response.sendRedirect("edit_student.jsp?id=" + studentId + "&error=Failed to update student!");
    }

} catch (ClassNotFoundException e) {
    response.sendRedirect("edit_student.jsp?id=" + studentId + "&error=JDBC Driver not found!");
} catch (SQLException e) {
    response.sendRedirect("edit_student.jsp?id=" + studentId + "&error=Database error: " + e.getMessage());
} finally {
    try { if (pstmt != null) pstmt.close(); } catch (SQLException ignore) {}
    try { if (conn != null) conn.close(); } catch (SQLException ignore) {}
}
%>
