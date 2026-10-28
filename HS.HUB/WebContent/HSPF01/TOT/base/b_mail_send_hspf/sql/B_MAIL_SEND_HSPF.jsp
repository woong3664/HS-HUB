<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@page import="org.json.simple.JSONArray"%>
<%@page import="org.json.simple.JSONValue"%>
<%@page import="net.sf.json.JSONObject"%>
<%@page import="java.io.PrintWriter"%>
<%@page import="java.io.StringWriter"%>
<%@page import="java.net.URLDecoder"%>
<%@page import="java.util.HashMap"%>
<%@page import="org.apache.commons.lang.StringUtils"%>
<%@ include file="/HSPF01/common/DB_Connection.jsp"%>
<%@ page import="java.util.*"%>

<%
	request.setCharacterEncoding("utf-8");
	ResultSet rs = null;
	CallableStatement cs = null;
	JSONObject jsonObject = new JSONObject();
	JSONArray jsonArray = new JSONArray();
	JSONObject subObject = null;

	try {
		String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "" : request.getParameter("V_COMP_ID").toUpperCase();
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE").toUpperCase();
		String V_BP_CD = request.getParameter("V_BP_CD") == null ? "" : request.getParameter("V_BP_CD").toUpperCase();
		String V_BP_NM = request.getParameter("V_BP_NM") == null ? "" : request.getParameter("V_BP_NM").toUpperCase();
		String V_BIZ_TYPE = request.getParameter("V_BIZ_TYPE") == null ? "" : request.getParameter("V_BIZ_TYPE").toUpperCase();
		String V_ORG_TYPE = request.getParameter("V_ORG_TYPE") == null ? "" : request.getParameter("V_ORG_TYPE").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();
		String V_MAIL_TITLE = request.getParameter("V_MAIL_TITLE") == null ? "" : request.getParameter("V_MAIL_TITLE");
 		String V_MAIL_CONTENT = request.getParameter("V_MAIL_CONTENT") == null ? "" : request.getParameter("V_MAIL_CONTENT");
		
		if (V_TYPE.equals("S") || V_TYPE.equals("S1") || V_TYPE.equals("S2")) {
			
			cs = conn.prepareCall("call USP_003_B_MAIL_SEND_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_BP_CD);//V_BP_CD
			cs.setString(4, V_BP_NM);//V_BP_NM
			cs.setString(5, V_BIZ_TYPE);//V_BIZ_TYPE
			cs.setString(6, V_ORG_TYPE);//V_ORG_TYPE
			cs.setString(7, "");//V_EMP_NAME
			cs.setString(8, "");//V_TEL_NO
			cs.setString(9, "");//V_HAND_TEL
			cs.setString(10, "");//V_EMAIL
			cs.setString(11, "");//V_SEND_TYPE
			cs.setString(12, "");//V_PARAM1
			cs.setString(13, "");//V_PARAM2
			cs.setString(14, "");//V_PARAM3
			cs.setString(15, "");//V_PARAM4
			cs.setString(16, "");//V_CP_NO
			cs.setString(17, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(18, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(18);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("BP_NM", rs.getString("BP_NM"));
				subObject.put("EMP_NAME", rs.getString("EMP_NAME"));
				subObject.put("TEL_NO", rs.getString("TEL_NO"));
				subObject.put("HAND_TEL", rs.getString("HAND_TEL"));
				subObject.put("SEND_TYPE", rs.getString("SEND_TYPE"));
				subObject.put("EMAIL", rs.getString("EMAIL"));
				subObject.put("LAST_SEND_DT", rs.getString("LAST_SEND_DT"));
				subObject.put("MAIL_CONTENT", rs.getString("MAIL_CONTENT"));
				subObject.put("MAIL_TITLE", rs.getString("MAIL_TITLE"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("SYNC")) {
			request.setCharacterEncoding("utf-8");

			String[] findList = { "#", "+", "&", "%", " " };
			String[] replList = { "%23", "%2B", "%26", "%25", "%20" };

			String data = request.getParameter("data");
			data = StringUtils.replaceEach(data, findList, replList);
			String jsonData = URLDecoder.decode(data, "UTF-8");
			String V_CP_NO = "";

			if (jsonData.lastIndexOf("},{") > 0) { //배열일경우
				JSONArray jsonAr = (JSONArray) JSONValue.parse(jsonData);

				for (int i = 0; i < jsonAr.size(); i++) {
					HashMap hashMap = (HashMap) jsonAr.get(i);
					V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString().toUpperCase();
					V_BP_CD = hashMap.get("BP_CD") == null ? "" : hashMap.get("BP_CD").toString();
					String V_EMP_NAME = hashMap.get("EMP_NAME") == null ? "" : hashMap.get("EMP_NAME").toString();
					String V_TEL_NO = hashMap.get("TEL_NO") == null ? "" : hashMap.get("TEL_NO").toString();
					String V_HAND_TEL = hashMap.get("HAND_TEL") == null ? "" : hashMap.get("HAND_TEL").toString();
					String V_EMAIL = hashMap.get("EMAIL") == null ? "" : hashMap.get("EMAIL").toString();
					String V_SEND_TYPE = hashMap.get("SEND_TYPE") == null ? "" : hashMap.get("SEND_TYPE").toString();
					
					if ((V_TYPE.equals("C") || V_TYPE.equals("C1") || V_TYPE.equals("C2")) && i == 0) {
						cs = conn.prepareCall("call USP_003_B_MAIL_SEND_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
						cs.setString(1, V_COMP_ID);//V_COMP_ID
						cs.setString(2, "CI");//V_TYPE
						cs.setString(3, V_BP_CD);//V_BP_CD
						cs.setString(4, "");//V_BP_NM
						cs.setString(5, "");//V_BIZ_TYPE
						cs.setString(6, "");//V_ORG_TYPE
						cs.setString(7, V_EMP_NAME);//V_EMP_NAME
						cs.setString(8, "");//V_TEL_NO
						cs.setString(9, "");//V_HAND_TEL
						cs.setString(10, "");//V_EMAIL
						cs.setString(11, "");//V_SEND_TYPE
						cs.setString(12, "");//V_PARAM1
						cs.setString(13, "");//V_PARAM2
						cs.setString(14, "");//V_PARAM3
						cs.setString(15, "");//V_PARAM4
						cs.setString(16, "");//V_CP_NO
						cs.setString(17, V_USR_ID);//V_USR_ID
						cs.registerOutParameter(18, com.tmax.tibero.TbTypes.CURSOR);
						cs.executeQuery();
						
						rs = (ResultSet) cs.getObject(18);
						while (rs.next()) {
							V_CP_NO = rs.getString("CP_NO");
						}
					}

					cs = conn.prepareCall("call USP_003_B_MAIL_SEND_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, V_BP_CD);//V_BP_CD
					cs.setString(4, "");//V_BP_NM
					cs.setString(5, "");//V_BIZ_TYPE
					cs.setString(6, "");//V_ORG_TYPE
					cs.setString(7, V_EMP_NAME);//V_EMP_NAME
					cs.setString(8, V_TEL_NO);//V_TEL_NO
					cs.setString(9, V_HAND_TEL);//V_HAND_TEL
					cs.setString(10, V_EMAIL);//V_EMAIL
					cs.setString(11, V_SEND_TYPE);//V_SEND_TYPE
					cs.setString(12, V_MAIL_TITLE);//V_PARAM1
					cs.setString(13, V_MAIL_CONTENT);//V_PARAM2
					cs.setString(14, "");//V_PARAM3
					cs.setString(15, "");//V_PARAM4
					cs.setString(16, V_CP_NO);//V_CP_NO
					cs.setString(17, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(18, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();
				}
			} else {
				JSONObject jsondata = JSONObject.fromObject(jsonData);

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString().toUpperCase();
				V_BP_CD = jsondata.get("BP_CD") == null ? "" : jsondata.get("BP_CD").toString();
				String V_EMP_NAME = jsondata.get("EMP_NAME") == null ? "" : jsondata.get("EMP_NAME").toString();
				String V_TEL_NO = jsondata.get("TEL_NO") == null ? "" : jsondata.get("TEL_NO").toString();
				String V_HAND_TEL = jsondata.get("HAND_TEL") == null ? "" : jsondata.get("HAND_TEL").toString();
				String V_EMAIL = jsondata.get("EMAIL") == null ? "" : jsondata.get("EMAIL").toString();
				String V_SEND_TYPE = jsondata.get("SEND_TYPE") == null ? "" : jsondata.get("SEND_TYPE").toString();
				
				if (V_TYPE.equals("C") || V_TYPE.equals("C1") || V_TYPE.equals("C2")) {
					cs = conn.prepareCall("call USP_003_B_MAIL_SEND_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID
					cs.setString(2, "CI");//V_TYPE
					cs.setString(3, V_BP_CD);//V_BP_CD
					cs.setString(4, "");//V_BP_NM
					cs.setString(5, "");//V_BIZ_TYPE
					cs.setString(6, "");//V_ORG_TYPE
					cs.setString(7, V_EMP_NAME);//V_EMP_NAME
					cs.setString(8, "");//V_TEL_NO
					cs.setString(9, "");//V_HAND_TEL
					cs.setString(10, "");//V_EMAIL
					cs.setString(11, "");//V_SEND_TYPE
					cs.setString(12, "");//V_PARAM1
					cs.setString(13, "");//V_PARAM2
					cs.setString(14, "");//V_PARAM3
					cs.setString(15, "");//V_PARAM4
					cs.setString(16, "");//V_CP_NO
					cs.setString(17, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(18, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();
					
					rs = (ResultSet) cs.getObject(18);
					while (rs.next()) {
						V_CP_NO = rs.getString("CP_NO");
					}
				}

				cs = conn.prepareCall("call USP_003_B_MAIL_SEND_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_BP_CD);//V_BP_CD
				cs.setString(4, "");//V_BP_NM
				cs.setString(5, "");//V_BIZ_TYPE
				cs.setString(6, "");//V_ORG_TYPE
				cs.setString(7, V_EMP_NAME);//V_EMP_NAME
				cs.setString(8, V_TEL_NO);//V_TEL_NO
				cs.setString(9, V_HAND_TEL);//V_HAND_TEL
				cs.setString(10, V_EMAIL);//V_EMAIL
				cs.setString(11, V_SEND_TYPE);//V_SEND_TYPE
				cs.setString(12, V_MAIL_TITLE);//V_PARAM1
				cs.setString(13, V_MAIL_CONTENT);//V_PARAM2
				cs.setString(14, "");//V_PARAM3
				cs.setString(15, "");//V_PARAM4
				cs.setString(16, V_CP_NO);//V_CP_NO
				cs.setString(17, V_USR_ID);//V_USR_ID
				cs.registerOutParameter(18, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();
			}
			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(V_CP_NO);
			pw.flush();
			pw.close();
		}

	} catch (Exception e) {
		response.setContentType("text/plain; charset=UTF-8");
		PrintWriter pw = response.getWriter();
		pw.print(e.toString());
		pw.flush();
		pw.close();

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


