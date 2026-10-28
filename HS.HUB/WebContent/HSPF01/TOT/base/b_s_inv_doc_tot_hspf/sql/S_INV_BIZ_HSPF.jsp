<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@page import="java.io.PrintWriter"%>
<%@page import="org.json.simple.JSONArray"%>
<%@page import="org.json.simple.JSONObject"%>
<%@page import="java.sql.*"%>
<%@page import="HSPLATFORM.HSCOMMON"%>
<%@page import="HSPLATFORM.DbConn"%>

<%
	DbConn dbcon = new DbConn();
	request.setCharacterEncoding("utf-8");
	JSONObject jsonObject = new JSONObject();
	JSONArray jsonArray = new JSONArray();
	JSONObject subObject = null;

	String BP_CD = request.getParameter("BP_CD") == null ? "" : request.getParameter("BP_CD").toUpperCase();
	String sql = "";
	String strField = "";

		sql = "SELECT BP_CD, BP_NM ";
		sql += "FROM S_INV_BIZ_HSPF ";
		sql += "WHERE BP_TYPE = 'A' ";
		sql += "  AND BP_CD LIKE '%" + BP_CD + "%' ";
		sql += " ORDER BY BP_NM ASC";

		strField = "BP_CD|BP_NM"; //리턴필드 정의		

	String debug_yn = "N";
	jsonArray = dbcon.select(sql, strField, debug_yn);

	jsonObject.put("success", true);
	jsonObject.put("resultList", jsonArray);

	response.setContentType("text/plain; charset=UTF-8");
	PrintWriter pw = response.getWriter();
	pw.print(jsonObject);
	pw.flush();
	pw.close();
%>