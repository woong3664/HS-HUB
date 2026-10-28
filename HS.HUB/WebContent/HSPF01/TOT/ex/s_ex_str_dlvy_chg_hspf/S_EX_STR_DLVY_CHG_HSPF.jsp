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
.bg-yellow {
    background-color: #ffffcc;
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

.myNumberField .x-form-text .x-form-item-label {
    display: flex;
    align-items: center;
    justify-content: center;
    text-align:center;
    height: 50px; /* 원하는 높이로 조정합니다 */
}

.myNumberField1 .x-form-text .x-form-item-label {
    display: flex;
    align-items: center;
    justify-content: center;
    text-align:center;
    height: 25px; /* 원하는 높이로 조정합니다 */
}

.my-field-container {
  border-color: rgba(128, 128, 128, 0.3); /* 회색 테두리 색상과 투명도 설정 */
  border-width: 1.5px;
  border-style: solid;
  background-color: #FFFFFF;
}

.my-field-container1 {
  border-color: rgba(128, 128, 128, 0.3); /* 회색 테두리 색상과 투명도 설정 */
  border-width: 1.5px;
  border-style: solid;
  background-color: #DDDDDD;
}

.myNumberFieldInput {
    font-size: 20px; /* 원하는 숫자 크기로 조정합니다 */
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
	String user_id = (String)session.getAttribute("user_id");
	String comp_id = (String)session.getAttribute("comp_id");
	
	if(user_id==null || user_id.equals("") || comp_id==null || comp_id.equals("")) {          
		out.println("<Script language='JavaScript'>window.parent.location.href='../../../../index.jsp';window.close();</Script>");
	}
%>