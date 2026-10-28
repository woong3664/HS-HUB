<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<!DOCTYPE html PUBLIC "-//W3C//DTD HTML 4.01 Transitional//EN" "http://www.w3.org/TR/html4/loose.dtd">
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<html>
<head>
<style>
.bg-gray {
    background-color: #e0e0e0;
}
.bg-green {
    background-color: #D8F6CE;
}
.bg-red .x-change-cell {
    background-color: #ffd8d8;
}

.blue-btn .x-btn-inner {
    color: #3367d6 !important;
    font-weight: 600;
    font-size: 13px;
}
.x-segmented-button-item-horizontal.x-segmented-button-first {
	border-color: #E3EBF9 !important;
	background-color: #99B3EB !important;
}
.x-segmented-button-item-horizontal.x-segmented-button-last {
	border-color: #E3EBF9 !important;
	background-color: #99B3EB !important;
}
.x-btn.x-btn-menu-active.x-btn-default-small, .x-btn.x-btn-pressed.x-btn-default-small {
	border-color: #C7D6F3 !important;
	background-color: #3367d6 !important;
}
</style>
<meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
<meta http-equiv="X-UA-Compatible" content="IE=Edge,chrome=1">
<script type="text/javascript"
	src="<c:url value='/ext6.5/build/ext-all.js'/>"></script>
<script type="text/javascript"
	src="<c:url value='/ext6.5/build/classic/theme-triton/theme-triton.js'/>"></script>
<link
	href="<c:url value='/'/>ext6.5/build/classic/theme-triton/resources/theme-triton-all.css"
	rel="stylesheet" type="text/css">
<script type="text/javascript"
	src="<c:url value='/ext6.5/build/packages/ux/classic/ux.js'/>"></script>
<script type="text/javascript"
	src="<c:url value='/ext6.5/build/packages/exporter/build/classic/exporter.js'/>"></script>
<script type="text/javascript"
	src="<c:url value='/ext6.5/build/classic/locale/locale-ko.js'/>"></script>
<script type="text/javascript" src="app.js"></script>
<link
	href="<c:url value='/'/>ext6.5/build/packages/font-awesome/resources/font-awesome-all.css"
	rel="stylesheet" type="text/css">
<link href="<c:url value='/'/>HSPF01/common/css/HSPF01_style.css"
	rel="stylesheet" type="text/css">
<%-- @include file = "/HSPF01/common/popup/Popup.jsp"--%>
<%@include file = "/HSPF01/common/function/passedIdCheck.jsp"%>

</head>
<body>
</body>
</html>

<%
	String user_id = (String)session.getAttribute("user_id");
	String comp_id = (String)session.getAttribute("comp_id");
	
	String passed_user_id = request.getParameter("user_id") ;
	String passed_comp_id = request.getParameter("comp_id") ;
	user_id = replacePassedIdIsNotNull(user_id, passed_user_id);
	comp_id = replacePassedIdIsNotNull(comp_id, passed_comp_id);

	
	if(user_id==null || user_id.equals("") || comp_id==null || comp_id.equals("")) {          
		out.println("<Script language='JavaScript'>window.parent.location.href='../../../../index.jsp';window.close();</Script>");
	}
%>