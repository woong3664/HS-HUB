<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html PUBLIC "-//W3C//DTD HTML 4.01 Transitional//EN" "http://www.w3.org/TR/html4/loose.dtd">
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<html>
<head>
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
<!-- <meta http-equiv="Content-Security-Policy" content="upgrade-insecure-requests"> -->
<style>
.af-item-disabled{
	color:#000!important;
	-webkit-text-fill-color: #000!important;
}

</style>
</head>
<body>
</body>
</html>

<%
	String user_id = (String)session.getAttribute("user_id");
	String comp_id = (String)session.getAttribute("comp_id");
	
	String S_TYPE = request.getParameter("S_TYPE");
	String S_MAST_PO_NO = request.getParameter("S_MAST_PO_NO");
	String S_PUR_NO = request.getParameter("S_PUR_NO");
	//String S_PUR_SEQ = request.getParameter("S_PUR_SEQ");
	
	request.setAttribute("S_TYPE", S_TYPE);
	request.setAttribute("S_MAST_PO_NO", S_MAST_PO_NO);
	request.setAttribute("S_PUR_NO", S_PUR_NO);
	//request.setAttribute("S_PUR_SEQ", S_PUR_SEQ);
	
	if(user_id==null || user_id.equals("") || comp_id==null || comp_id.equals("")) {          
		out.println("<Script language='JavaScript'>window.parent.location.href='../../../../index.jsp';window.close();</Script>");
	}
%>

<body>
	<input type="hidden" id="H_TYPE" value="<%=request.getAttribute("S_TYPE")%>" />
	<input type="hidden" id="H_MAST_PO_NO" value="<%=request.getAttribute("S_MAST_PO_NO")%>" />
	<input type="hidden" id="H_PUR_NO" value="<%=request.getAttribute("S_PUR_NO")%>" />
	<!--<input type="hidden" id="H_PUR_SEQ" value="<%=request.getAttribute("S_PUR_SEQ")%>" />-->
</body>

<script type="text/javascript">
</script>