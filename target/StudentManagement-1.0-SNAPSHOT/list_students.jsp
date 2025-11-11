<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="java.net.URLEncoder" %>
<%@ page import="java.util.regex.*" %>

<%-- ===== Helper: highlight keyword (case-insensitive, safe) ===== --%>
<%!
private static String highlightTerm(String text, String kw){
    if (text == null) return "N/A";
    if (kw == null || kw.trim().isEmpty()) return text;
    try {
        Pattern p = Pattern.compile(Pattern.quote(kw), Pattern.CASE_INSENSITIVE | Pattern.UNICODE_CASE);
        Matcher m = p.matcher(text);
        StringBuffer sb = new StringBuffer();
        while (m.find()) {
            m.appendReplacement(sb, "<mark>" + Matcher.quoteReplacement(m.group()) + "</mark>");
        }
        m.appendTail(sb);
        return sb.toString();
    } catch (Exception e) {
        return text;
    }
}
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Student List</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; background-color: #f5f5f5; }
        h1 { color: #333; }

        .message { padding: 10px; margin-bottom: 20px; border-radius: 5px; }
        .success { background-color: #d4edda; color: #155724; border: 1px solid #c3e6cb; }
        .error   { background-color: #f8d7da; color: #721c24; border: 1px solid #f5c6cb; }

        .btn { display: inline-block; padding: 10px 20px; margin-bottom: 20px;
               background-color: #007bff; color: white; text-decoration: none; border-radius: 5px; }

        .search-form { margin: 12px 0 18px 0; }
        .search-form input[type="text"]{ padding:9px; width:280px; border:1px solid #ddd; border-radius:4px; }
        .search-form button, .search-form a {
            display:inline-block; padding:9px 16px; border-radius:4px; text-decoration:none;
            border:none; cursor:pointer; margin-left:6px;
        }
        .search-form button { background:#28a745; color:#fff; }
        .search-form a { background:#6c757d; color:#fff; }

        table { width: 100%; border-collapse: collapse; background-color: white; }
        th { background-color: #007bff; color: white; padding: 12px; text-align: left; }
        td { padding: 10px; border-bottom: 1px solid #ddd; }
        tr:hover { background-color: #f8f9fa; }
        .action-link { color: #007bff; text-decoration: none; margin-right: 10px; }
        .delete-link { color: #dc3545; }

        .pagination { margin-top: 12px; }
        .pagination a, .pagination strong {
            display:inline-block; padding:6px 10px; margin-right:4px; border:1px solid #ddd; border-radius:4px;
            text-decoration:none; background:#fff; color:#007bff;
        }
        .pagination strong { background:#007bff; color:#fff; border-color:#007bff; }

        mark { background: #fff59d; padding: 0 2px; border-radius: 2px; }

        @media (max-width: 768px) {
            table { font-size: 12px; }
            th, td { padding: 8px; }
        }
    </style>
</head>
<body>
    <h1>📚 Student Management System</h1>

    <% if (request.getParameter("message") != null) { %>
      <div class="message success"><%= request.getParameter("message") %></div>
    <% } %>
    <% if (request.getParameter("error") != null) { %>
      <div class="message error"><%= request.getParameter("error") %></div>
    <% } %>

    <a href="add_student.jsp" class="btn">➕ Add New Student</a>

    <!-- Search -->
    <form action="list_students.jsp" method="GET" class="search-form">
        <input type="text" name="keyword" placeholder="Search by name, code, email or major..."
               value="<%= request.getParameter("keyword") != null ? request.getParameter("keyword") : "" %>" />
        <button type="submit">Search</button>
        <% if (request.getParameter("keyword") != null && !request.getParameter("keyword").trim().isEmpty()) { %>
          <a href="list_students.jsp">Clear</a>
        <% } %>
    </form>

    <table>
        <thead>
            <tr>
                <th>ID</th>
                <th>Student Code</th>
                <th>Full Name</th>
                <th>Email</th>
                <th>Major</th>
                <th>Created At</th>
                <th>Actions</th>
            </tr>
        </thead>
        <tbody>
<%
    request.setCharacterEncoding("UTF-8");

    String keyword = request.getParameter("keyword");
    String pageParam = request.getParameter("page");
    int currentPage = 1;
    try { if (pageParam != null) currentPage = Math.max(1, Integer.parseInt(pageParam)); } catch (NumberFormatException ignore) {}
    int recordsPerPage = 10;
    int offset = (currentPage - 1) * recordsPerPage;

    Connection conn = null;
    PreparedStatement listStmt = null;
    PreparedStatement countStmt = null;
    ResultSet rs = null, rsCount = null;
    int totalRecords = 0;

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(
                "jdbc:mysql://localhost:3306/student_management",
                "root",
                "Kiran2k4@"
        );

        if (keyword != null && !keyword.trim().isEmpty()) {
            String p = "%" + keyword.trim().toLowerCase() + "%";

            // Count
            countStmt = conn.prepareStatement(
                "SELECT COUNT(*) FROM students " +
                "WHERE LOWER(full_name) LIKE ? " +
                "   OR LOWER(student_code) LIKE ? " +
                "   OR LOWER(COALESCE(email,'')) LIKE ? " +
                "   OR LOWER(COALESCE(major,'')) LIKE ?"
            );
            countStmt.setString(1, p);
            countStmt.setString(2, p);
            countStmt.setString(3, p);
            countStmt.setString(4, p);

            // List
            listStmt = conn.prepareStatement(
                "SELECT id, student_code, full_name, email, major, created_at " +
                "FROM students " +
                "WHERE LOWER(full_name) LIKE ? " +
                "   OR LOWER(student_code) LIKE ? " +
                "   OR LOWER(COALESCE(email,'')) LIKE ? " +
                "   OR LOWER(COALESCE(major,'')) LIKE ? " +
                "ORDER BY id DESC LIMIT ? OFFSET ?"
            );
            listStmt.setString(1, p);  // full_name
            listStmt.setString(2, p);  // student_code
            listStmt.setString(3, p);  // email
            listStmt.setString(4, p);  // major
            listStmt.setInt(5, recordsPerPage);
            listStmt.setInt(6, offset);

        } else {
            // Count all
            countStmt = conn.prepareStatement("SELECT COUNT(*) FROM students");

            // List all
            listStmt = conn.prepareStatement(
                "SELECT id, student_code, full_name, email, major, created_at " +
                "FROM students ORDER BY id DESC LIMIT ? OFFSET ?"
            );
            listStmt.setInt(1, recordsPerPage);
            listStmt.setInt(2, offset);
        }

        rsCount = countStmt.executeQuery();
        if (rsCount.next()) totalRecords = rsCount.getInt(1);

        rs = listStmt.executeQuery();
        while (rs.next()) {
            String code  = rs.getString("student_code");
            String name  = rs.getString("full_name");
            String mail  = rs.getString("email");
            String major = rs.getString("major");
%>
            <tr>
                <td><%= rs.getInt("id") %></td>
                <td><%= highlightTerm(code,  keyword) %></td>
                <td><%= highlightTerm(name,  keyword) %></td>
                <td><%= highlightTerm(mail,  keyword) %></td>
                <td><%= highlightTerm(major, keyword) %></td>
                <td><%= rs.getTimestamp("created_at") %></td>
                <td>
                    <a href="edit_student.jsp?id=<%= rs.getInt("id") %>" class="action-link">✏️ Edit</a>
                    <a href="delete_student.jsp?id=<%= rs.getInt("id") %>" class="action-link delete-link"
                       onclick="return confirm('Are you sure?')">🗑️ Delete</a>
                </td>
            </tr>
<%
        }
    } catch (ClassNotFoundException e) {
        out.println("<tr><td colspan='7'>Error: JDBC Driver not found!</td></tr>");
        e.printStackTrace();
    } catch (SQLException e) {
        out.println("<tr><td colspan='7'>Database Error: " + e.getMessage() + "</td></tr>");
        e.printStackTrace();
    } finally {
        try { if (rs != null) rs.close(); } catch (SQLException ignore) {}
        try { if (rsCount != null) rsCount.close(); } catch (SQLException ignore) {}
        try { if (listStmt != null) listStmt.close(); } catch (SQLException ignore) {}
        try { if (countStmt != null) countStmt.close(); } catch (SQLException ignore) {}
        try { if (conn != null) conn.close(); } catch (SQLException ignore) {}
    }
%>
        </tbody>
    </table>

<%
    int totalPages = (int) Math.ceil((double) totalRecords / recordsPerPage);
    String extra = "";
    if (keyword != null && !keyword.trim().isEmpty()) {
        try { extra = "&keyword=" + URLEncoder.encode(keyword, "UTF-8"); }
        catch (Exception ignore) { extra = "&keyword=" + keyword; }
    }
%>
    <div class="pagination">
        <% if (currentPage > 1) { %>
            <a href="list_students.jsp?page=<%= currentPage - 1 %><%= extra %>">Previous</a>
        <% } %>

        <% for (int i = 1; i <= totalPages; i++) { %>
            <% if (i == currentPage) { %>
                <strong><%= i %></strong>
            <% } else { %>
                <a href="list_students.jsp?page=<%= i %><%= extra %>"><%= i %></a>
            <% } %>
        <% } %>

        <% if (currentPage < totalPages) { %>
            <a href="list_students.jsp?page=<%= currentPage + 1 %><%= extra %>">Next</a>
        <% } %>
    </div>

    <script>
      // Auto-hide messages sau 3 giây
      setTimeout(function(){
        document.querySelectorAll('.message').forEach(function(el){ el.style.display='none'; });
      },3000);
    </script>
</body>
</html>
