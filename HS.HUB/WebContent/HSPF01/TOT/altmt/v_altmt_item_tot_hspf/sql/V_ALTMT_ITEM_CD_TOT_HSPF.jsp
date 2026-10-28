<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@page import="org.json.simple.JSONArray"%>
<%@page import="org.json.simple.JSONValue"%>
<%@page import="org.json.simple.JSONObject"%>
<%@page import="org.json.simple.parser.JSONParser"%>
<%@page import="java.io.PrintWriter"%>
<%@page import="java.io.StringWriter"%>
<%@page import="java.net.URLDecoder"%>
<%@page import="java.util.HashMap"%>
<%@page import="java.text.DateFormat"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.util.Calendar"%>
<%@page import="java.util.Date"%>
<%@page import="org.apache.commons.lang.StringUtils"%>
<%@ include file="/HSPF01/common/DB_Connection.jsp"%>
<%@ page import="java.util.Enumeration"%>

<%
	request.setCharacterEncoding("utf-8");
	ResultSet rs = null;
	CallableStatement cs = null;
	JSONObject jsonObject = new JSONObject();
	JSONArray jsonArray = new JSONArray();
	JSONArray jsonArray2 = new JSONArray();
	JSONObject subObject = null;

	try {
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE");
		String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "" : request.getParameter("V_COMP_ID").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();
		
		String ip = null;
		String sql = "";
        ip = request.getHeader("X-Forwarded-For");
        if (ip == null || ip.length() == 0 || "unknown".equalsIgnoreCase(ip)) { 
            ip = request.getHeader("Proxy-Client-IP"); 
        } 
        if (ip == null || ip.length() == 0 || "unknown".equalsIgnoreCase(ip)) { 
            ip = request.getHeader("WL-Proxy-Client-IP"); 
        } 
        if (ip == null || ip.length() == 0 || "unknown".equalsIgnoreCase(ip)) { 
            ip = request.getHeader("HTTP_CLIENT_IP"); 
        } 
        if (ip == null || ip.length() == 0 || "unknown".equalsIgnoreCase(ip)) { 
            ip = request.getHeader("HTTP_X_FORWARDED_FOR"); 
        }
        if (ip == null || ip.length() == 0 || "unknown".equalsIgnoreCase(ip)) { 
            ip = request.getHeader("X-Real-IP"); 
        }
        if (ip == null || ip.length() == 0 || "unknown".equalsIgnoreCase(ip)) { 
            ip = request.getHeader("X-RealIP"); 
        }
        if (ip == null || ip.length() == 0 || "unknown".equalsIgnoreCase(ip)) { 
            ip = request.getHeader("REMOTE_ADDR");
        }
        if (ip == null || ip.length() == 0 || "unknown".equalsIgnoreCase(ip)) { 
            ip = request.getRemoteAddr(); 
        }
        
        
        String jsonParams = "";
        
        Enumeration params = request.getParameterNames();
     	while (params.hasMoreElements()){
     	    String name = (String)params.nextElement();
     	   jsonParams += name + "=" + request.getParameter(name) + "&";
     	}
     	
     	cs = conn.prepareCall("call USP_Z_LOG_INS(?,?,?,?,?,?)");
     	cs.setString(1, V_COMP_ID); //V_COMP_ID 			
		cs.setString(2, V_TYPE); //V_TYPE 				
		cs.setString(3, ip); // 			
		cs.setString(4, jsonParams); // 			
		cs.setString(5, V_USR_ID); // 			
		cs.setString(6, "V_ALTMT_ITEM_CD_TOT_HSPF"); // 	
		cs.executeQuery();

		if(V_TYPE.equals("MAKER")) {
			String V_ITEM_CD = request.getParameter("V_ITEM_CD") == null ? "" : request.getParameter("V_ITEM_CD").toUpperCase();
			
			sql += " SELECT DISTINCT MAKER ";
			sql += " FROM B_ITEM_HSPF ";
			sql += " WHERE ITEM_CD = '" + V_ITEM_CD + "' ";
			rs = stmt.executeQuery(sql);

			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("MAKER", rs.getString("MAKER"));
				jsonArray.add(subObject);
			}
		} if(V_TYPE.equals("ITM_ORIGIN")) {
			String V_ITEM_CD = request.getParameter("V_ITEM_CD") == null ? "" : request.getParameter("V_ITEM_CD").toUpperCase();
			sql += " SELECT DISTINCT ORIGIN FROM B_ITEM_HSPF ";
			sql += " WHERE COMP_ID = 'HSN' AND ITEM_CD = '" + V_ITEM_CD + "' ";
			rs = stmt.executeQuery(sql);

			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("ORIGIN", rs.getString("ORIGIN"));
				jsonArray.add(subObject);
			}
		} else if(V_TYPE.equals("ORIGIN")) {
			sql += " SELECT DTL_CD, DTL_NM, DTL_NM_ENG  ";
			sql += " FROM B_DTL_INFO ";
			sql += " WHERE MAST_CD = 'BA46' ";
			rs = stmt.executeQuery(sql);

			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("DTL_CD", rs.getString("DTL_CD"));
				subObject.put("DTL_NM", rs.getString("DTL_NM"));
				subObject.put("DTL_NM_ENG", rs.getString("DTL_NM_ENG"));
				jsonArray.add(subObject);
			}
		} else if(V_TYPE.equals("BP")) {
			sql += " SELECT BP_CD, BP_NM, MAKER FROM B_BIZ_HSPF A ";
			sql += " WHERE COMP_ID = '" + V_COMP_ID + "' ORDER BY BP_NM; ";
			rs = stmt.executeQuery(sql);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("BP_NM", rs.getString("BP_NM"));
				subObject.put("MAKER", rs.getString("MAKER"));
				jsonArray.add(subObject);
			}	
		}
		jsonObject.put("success", true);
		jsonObject.put("resultList", jsonArray);
		
		response.setContentType("text/plain; charset=UTF-8");
		PrintWriter pw = response.getWriter();
		pw.print(jsonObject);
		pw.flush();
	} catch (Exception e) {
		e.printStackTrace();
	} finally {
		if (cs != null) try {
			cs.close();
		} catch (SQLException ex) {}
		if (rs != null) try {
			rs.close();
		} catch (SQLException ex) {}
		if (stmt != null) try {
			stmt.close();
		} catch (SQLException ex) {}
		if (conn != null) try {
			conn.close();
		} catch (SQLException ex) {}
	}
	
%>

<%!

%>


