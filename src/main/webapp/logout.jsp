
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" trimDirectiveWhitespaces="true" %>
<%@ include file="WEB-INF/jspf/db.jspf" %>
<%
if ("POST".equalsIgnoreCase(request.getMethod())) {
    session.invalidate();
}
response.sendRedirect("index.jsp");
%>
