<% 
// 	response.addHeader("P3P", "CP-NOI CURa ADMa DEVa TAIa OUR DELa BUS IND PHY ONL UNI COM NAV INT DEM PRE"); 
%>


<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html PUBLIC "-//W3C//DTD HTML 4.01 Transitional//EN" "http://www.w3.org/TR/html4/loose.dtd">
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<html>
<head>


<meta http-equiv="p3p" content='CP="CAO DSP AND SO " policyref="/w3c/p3p.xml"' >
<meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
<meta http-equiv="X-UA-Compatible" content="IE=Edge,chrome=1">
<script type="text/javascript" src="<c:url value='/ext6.5/build/ext-all.js'/>"></script>
<script type="text/javascript" src="<c:url value='/ext6.5/build/classic/theme-triton/theme-triton.js'/>"></script>
<link href="<c:url value='/'/>ext6.5/build/classic/theme-triton/resources/theme-triton-all.css" rel="stylesheet" type="text/css">
<script type="text/javascript" src="<c:url value='/ext6.5/build/packages/ux/classic/ux.js'/>"></script>
<script type="text/javascript" src="<c:url value='/ext6.5/build/packages/exporter/build/classic/exporter.js'/>"></script>
<script type="text/javascript" src="<c:url value='/ext6.5/build/classic/locale/locale-ko.js'/>"></script>
<script type="text/javascript" src="app.js"></script>
<link href="<c:url value='/'/>ext6.5/build/packages/font-awesome/resources/font-awesome-all.css" rel="stylesheet" type="text/css">
<link href="<c:url value='/'/>HSPF01/common/css/HSPF01_style.css" rel="stylesheet" type="text/css">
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
	
	
	
	/*
	if(passed_user_id == null){
		//System.out.println("passed_user_id is null");
	}
	else{
		user_id = passed_user_id;
	}
	
	if(passed_comp_id == null){
		//System.out.println("passed_comp_id is null");
	}
	else{
		comp_id = passed_comp_id;
	}
	*/

	
	if(user_id==null || user_id.equals("") || comp_id==null || comp_id.equals("")) {          
		out.println("<Script language='JavaScript'>window.parent.location.href='../../../../index.jsp';window.close();</Script>");
	}
%>