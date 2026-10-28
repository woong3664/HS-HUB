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
.blue-button{
    background:#3367d6 !important;
    background-color: #3367d6 !important;
    border: #3367d6 !important;
    color: #3367d6 !important;
}
.blue-button .x-btn-inner {
	background:#3367d6;
	background-color: #3367d6;
    color: #ffffff;
}
.my-btn {
	opacity: 0.5;
	cursor:default;
	pointer-events:none;
}
.my-text .x-form-text-file {
    background-color: #D8F6CE;
}

.drag-file-ct .x-innerhtml {
  pointer-events: none;
}

.drag-file-fadeout {
  opacity: 0;
  -webkit-transition: all 1s ease-in-out;
  transition: all 1s ease-in-out;
}

.drag-file-label {
  font-size: 18px;
  padding-top: 30px;
  text-align: center;
  pointer-events: none;
}

.drag-file-icon {
  font-family: FontAwesome;
  display: block;
  font-size: 64px;
  margin-top: 50px;
  text-align: center;
  pointer-events: none;
}
.active .drag-file-icon {
  display: block;
}
.active .drag-file-icon:after {
  content: "\f058";
  color: #8BC34A;
}
.dropped .drag-file-icon {
  display: block;
}
.dropped .drag-file-icon:after {
  content: "\f013";
  color: #9E9E9E;
}
.nosupport .drag-file-icon {
  display: block;
}
.nosupport .drag-file-icon:after {
  content: "\f119";
  color: #9E9E9E;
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
</head>
<body>
</body>
</html>

<%
	//String user_id = session.getAttribute("user_id") == null ? "" : (String)session.getAttribute("user_id");
	//String comp_id = session.getAttribute("comp_id") == null ? "" : (String)session.getAttribute("comp_id");
	
	String S_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID");
	String S_BP_CD = request.getParameter("V_BP_CD") == null ? "" : request.getParameter("V_BP_CD");
	
	request.setAttribute("S_USR_ID", S_USR_ID);
	request.setAttribute("S_BP_CD", S_BP_CD);
	
	//if(user_id==null || user_id.equals("") || comp_id==null || comp_id.equals("")) {          
		//out.println("<Script language='JavaScript'>window.parent.location.href='../../../../index.jsp';window.close();</Script>");
	//}
%>

<body>
	<input type="hidden" id="H_USR_ID" value="<%=request.getAttribute("S_USR_ID")%>" />
	<input type="hidden" id="H_BP_CD" value="<%=request.getAttribute("S_BP_CD")%>" />
</body>

<script type="text/javascript">
</script>
