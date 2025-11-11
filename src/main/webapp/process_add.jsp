<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*,java.sql.Types"%>
<%
request.setCharacterEncoding("UTF-8");

// Lấy dữ liệu từ form
String studentCode = request.getParameter("student_code");
String fullName    = request.getParameter("full_name");
String email       = request.getParameter("email");
String major       = request.getParameter("major");

// --- Validation server-side ---
if (studentCode == null || studentCode.trim().isEmpty()
    || fullName == null || fullName.trim().isEmpty()) {
    response.sendRedirect("add_student.jsp?error=Required fields are missing!");
    return;
}
if (!studentCode.matches("[A-Z]{2}[0-9]{3,}")) {
    response.sendRedirect("add_student.jsp?error=Student code must be 2 uppercase letters + 3+ digits");
    return;
}
if (email != null && !email.trim().isEmpty()) {
    if (!email.matches("^[A-Za-z0-9+_.-]+@(.+)$")) {
        response.sendRedirect("add_student.jsp?error=Invalid email format");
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

    String sql = "INSERT INTO students (student_code, full_name, email, major) VALUES (?, ?, ?, ?)";
    pstmt = conn.prepareStatement(sql);

    pstmt.setString(1, studentCode.trim());
    pstmt.setString(2, fullName.trim());
    if (email == null || email.trim().isEmpty()) {
        pstmt.setNull(3, Types.VARCHAR);
    } else {
        pstmt.setString(3, email.trim());
    }
    if (major == null || major.trim().isEmpty()) {
        pstmt.setNull(4, Types.VARCHAR);
    } else {
        pstmt.setString(4, major.trim());
    }

    int rows = pstmt.executeUpdate();
    if (rows > 0) {
        response.sendRedirect("list_students.jsp?message=Student added successfully!");
    } else {
        response.sendRedirect("add_student.jsp?error=Failed to add student!");
    }

} catch (ClassNotFoundException e) {
    response.sendRedirect("add_student.jsp?error=JDBC Driver not found!");
} catch (SQLException e) {
    // 1062: Duplicate entry (trùng student_code UNIQUE)
    if (e.getErrorCode() == 1062) {
        response.sendRedirect("add_student.jsp?error=Student code already exists!");
    } else {
        response.sendRedirect("add_student.jsp?error=Database error: " + e.getMessage());
    }
} finally {
    try { if (pstmt != null) pstmt.close(); } catch (SQLException ignore) {}
    try { if (conn != null) conn.close(); } catch (SQLException ignore) {}
}
%>
