<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html PUBLIC "-//W3C//DTD HTML 4.01 Transitional//EN" "http://www.w3.org/TR/html4/loose.dtd">
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<html>
<head>
<meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
<meta http-equiv="X-UA-Compatible" content="IE=Edge,chrome=1">

<style>
.color-change .x-change-cell {
    color:green;
    font-weight: 500;
}
.customred > .x-column-header-inner {
    color: red;
}
.customblue > .x-column-header-inner {
    color: blue;
}
.fc-day-sat a {
color: blue;
text-decoration: none;
}
.fc-day-sun a {
color: red;
text-decoration: none;
}
.bg-green {
    background-color: #D8F6CE;
}
.my-label {
  display: flex;
  align-items: center;
  justify-content: center;
  height: 35px; /* 라벨의 높이를 지정하거나 필요한 크기로 조정 */
}
.my-field-container {
  border-color: rgba(128, 128, 128, 0.3); /* 회색 테두리 색상과 투명도 설정 */
  border-width: 1.5px;
  border-style: solid;
  background-color: #FFFFFF;
}
</style>
<script type="text/javascript" src="<c:url value='/ext6.5/build/ext-all.js'/>"></script>
<script type="text/javascript" src="<c:url value='/ext6.5/build/classic/theme-triton/theme-triton.js'/>"></script>
<link href="<c:url value='/'/>ext6.5/build/classic/theme-triton/resources/theme-triton-all.css" rel="stylesheet" type="text/css">
<script type="text/javascript" src="<c:url value='/ext6.5/build/packages/ux/classic/ux.js'/>"></script>
<script type="text/javascript" src="<c:url value='/ext6.5/build/packages/exporter/build/classic/exporter.js'/>"></script>
<script type="text/javascript" src="<c:url value='/ext6.5/build/classic/locale/locale-ko.js'/>"></script>
<script src="/HSPF01/common/assets/fullcalendar/dist/index.global.js"></script>
<script src="/HSPF01/common/assets/fullcalendar/packages/core/locales-all.global.js"></script>
<script src="/HSPF01/common/assets/fullcalendar/packages/core/locales/ko.global.min.js"></script>
<script type="text/javascript" src="app.js"></script>
<link href="<c:url value='/'/>ext6.5/build/packages/font-awesome/resources/font-awesome-all.css" rel="stylesheet" type="text/css">
<link href="<c:url value='/'/>HSPF01/common/css/HSPF01_style.css" rel="stylesheet" type="text/css">
<style>
	#calendar {max-height:690px;}
	.fc-myCustomButton-button{margin-left:3px!important;background-color:white!important;border-radius:0px!important;border:1px solid #3367d6!important;color:#3367d6!important;font-weight:600!important;}
	.fc-popover-body{max-height:180px;overflow:auto;}
</style>
<%-- @include file = "/HSPF01/common/popup/Popup.jsp"--%>
</head>
<body>
</body>
</html>

<%
	String user_id = (String)session.getAttribute("user_id");
	String comp_id = (String)session.getAttribute("comp_id");
	
	String S_TYPE = request.getParameter("S_TYPE");
	String S_MAST_CN_NO = request.getParameter("S_MAST_CN_NO");
	
	request.setAttribute("S_TYPE", S_TYPE);
	request.setAttribute("S_MAST_CN_NO", S_MAST_CN_NO);
	
	if(user_id==null || user_id.equals("") || comp_id==null || comp_id.equals("")) {          
		out.println("<Script language='JavaScript'>window.parent.location.href='../../../../index.jsp';window.close();</Script>");
	}
%>

<body>
	<input type="hidden" id="H_TYPE" value="<%=request.getAttribute("S_TYPE")%>" />
	<input type="hidden" id="H_MAST_CN_NO" value="<%=request.getAttribute("S_MAST_CN_NO")%>" />
</body>