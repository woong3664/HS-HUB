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
<%@page import="org.apache.commons.lang.StringUtils"%>
<%@ include file="/HSPF01/common/DB_Connection.jsp"%>

<%@page import="java.net.*"%>
<%@page import="java.io.*"%>
<%@page import="java.lang.reflect.InvocationTargetException"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.util.Date"%>
<%@page import="java.util.Properties"%>
<%@page import="java.nio.file.Files"%>
<%@page import="java.nio.file.Path"%>
<%@page import="java.nio.file.Paths"%>
<%@ page import="java.nio.file.LinkOption"%>
<%@ page import="org.apache.commons.beanutils.BeanUtils"%>

<%
	request.setCharacterEncoding("utf-8");
	ResultSet rs = null;
	CallableStatement cs = null;
	CallableStatement cs2 = null;
	JSONObject jsonObject = new JSONObject();
	JSONArray jsonArray = new JSONArray();
	JSONObject subObject = null;

	try {
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE");
		String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "" : request.getParameter("V_COMP_ID").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();
		String V_YYYYMM = (request.getParameter("V_YYYYMM") == null || request.getParameter("V_YYYYMM").equals("null") || request.getParameter("V_YYYYMM").equals("")) ? "" : request.getParameter("V_YYYYMM").toString().substring(0, 10);
		String V_BP_CD = request.getParameter("V_BP_CD") == null ? "" : request.getParameter("V_BP_CD").toUpperCase();
		
		if (V_TYPE.equals("T1S")) {
			cs = conn.prepareCall("call USP_S_FORWARD_FRE_MGM_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_TYPE);//V_TYPE 
			cs.setString(2, V_COMP_ID);//V_COMP_ID 
			cs.setString(3, V_USR_ID);//V_COMP_ID 
			cs.setString(4, V_BP_CD);//V_COMP_ID 
			cs.setString(5, V_YYYYMM);//V_COMP_ID 
			cs.setString(6, "");//V_COMP_ID 
			cs.setString(7, "");//V_COMP_ID 
			cs.setString(8, "");//V_COMP_ID 
			cs.setString(9, "");//V_COMP_ID 
			cs.setString(10, "");//V_COMP_ID 
			cs.setString(11, "");//V_COMP_ID
			cs.setString(12, "");//V_COMP_ID
			cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(13);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("PORT_CD", rs.getString("PORT_CD"));
				subObject.put("PORT_NM", rs.getString("PORT_NM"));
				subObject.put("FT20", rs.getString("FT20"));
				subObject.put("SHIP1", rs.getString("SHIP1"));
				subObject.put("FT40", rs.getString("FT40"));
				subObject.put("SHIP2", rs.getString("SHIP2"));
				subObject.put("REMARK", rs.getString("REMARK"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		}
		else if (V_TYPE.equals("T2S")) {
			cs = conn.prepareCall("call USP_S_FORWARD_FRE_MGM_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_TYPE);//V_TYPE 
			cs.setString(2, V_COMP_ID);//V_COMP_ID 
			cs.setString(3, V_USR_ID);//V_COMP_ID 
			cs.setString(4, V_BP_CD);//V_COMP_ID 
			cs.setString(5, V_YYYYMM);//V_COMP_ID 
			cs.setString(6, "");//V_COMP_ID 
			cs.setString(7, "");//V_COMP_ID 
			cs.setString(8, "");//V_COMP_ID 
			cs.setString(9, "");//V_COMP_ID 
			cs.setString(10, "");//V_COMP_ID 
			cs.setString(11, "");//V_COMP_ID
			cs.setString(12, "");//V_COMP_ID 
			cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(13);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("YYYYMM", rs.getString("YYYYMM"));
				subObject.put("PORT_CD", rs.getString("PORT_CD"));
				subObject.put("PORT_NM", rs.getString("PORT_NM"));
				subObject.put("FT20", rs.getString("FT20"));
				subObject.put("SHIP1", rs.getString("SHIP1"));
				subObject.put("FT40", rs.getString("FT40"));
				subObject.put("SHIP2", rs.getString("SHIP2"));
				subObject.put("REMARK", rs.getString("REMARK"));
				subObject.put("BP_NM", rs.getString("BP_NM"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("T3S")) {
			cs = conn.prepareCall("call USP_S_FORWARD_FRE_MGM_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_TYPE);//V_TYPE 
			cs.setString(2, V_COMP_ID);//V_COMP_ID 
			cs.setString(3, V_USR_ID);//V_COMP_ID 
			cs.setString(4, V_BP_CD);//V_COMP_ID 
			cs.setString(5, "");//V_COMP_ID 
			cs.setString(6, "");//V_COMP_ID 
			cs.setString(7, "");//V_COMP_ID 
			cs.setString(8, "");//V_COMP_ID 
			cs.setString(9, "");//V_COMP_ID 
			cs.setString(10, "");//V_COMP_ID 
			cs.setString(11, "");//V_COMP_ID
			cs.setString(12, "");//V_COMP_ID 
			cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(13);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("DTL_CD", rs.getString("DTL_CD"));
				subObject.put("DTL_NM", rs.getString("DTL_NM"));
				subObject.put("BF_DTL_CD", rs.getString("BF_DTL_CD"));
				subObject.put("BP_NM", rs.getString("BP_NM"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();
		}
		
		else if (V_TYPE.equals("T3S_C")) {
			String V_DTL_CD = request.getParameter("V_DTL_CD") == null ? "" : request.getParameter("V_DTL_CD").toUpperCase();
		
			cs = conn.prepareCall("call USP_S_FORWARD_FRE_MGM_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_TYPE);//V_TYPE 
			cs.setString(2, V_COMP_ID);//V_COMP_ID 
			cs.setString(3, V_USR_ID);//V_USR_ID 
			cs.setString(4, V_BP_CD);//V_BP_CD 
			cs.setString(5, "");//V_YYYYMM 
			cs.setString(6, V_DTL_CD);//V_PORT_CD 
			cs.setString(7, "");//V_PORT_NM 
			cs.setString(8, "");//V_FT20 
			cs.setString(9, "");//V_SHIP1 
			cs.setString(10, "");//V_FT40 
			cs.setString(11, "");//V_SHIP2
			cs.setString(12, "");//V_REMARK 			
			cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(13);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("V_CNT", rs.getString("V_CNT"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();
		}
		
		else if (V_TYPE.equals("SYNC1")) {
			request.setCharacterEncoding("utf-8");
			String[] findList = { "#", "+", "&", "%", " " };
			String[] replList = { "%23", "%2B", "%26", "%25", "%20" };

			String data = request.getParameter("data");
			data = StringUtils.replaceEach(data, findList, replList);
			String jsonData = URLDecoder.decode(data, "UTF-8");

			if (jsonData.lastIndexOf("},{") > 0) { //배열일경우
				JSONArray jsonAr = (JSONArray) JSONValue.parse(jsonData);

				for (int i = 0; i < jsonAr.size(); i++) {
					HashMap hashMap = (HashMap) jsonAr.get(i);
					V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString();
					String V_PORT_CD = hashMap.get("PORT_CD") == null ? "" : hashMap.get("PORT_CD").toString();
					String V_PORT_NM = hashMap.get("PORT_NM") == null ? "" : hashMap.get("PORT_NM").toString();
					String V_FT20 = hashMap.get("FT20") == null ? "" : hashMap.get("FT20").toString();
					String V_SHIP1 = hashMap.get("SHIP1") == null ? "" : hashMap.get("SHIP1").toString();
					String V_FT40 = hashMap.get("FT40") == null ? "" : hashMap.get("FT40").toString();
					String V_SHIP2 = hashMap.get("SHIP2") == null ? "" : hashMap.get("SHIP2").toString();
					String V_REMARK = hashMap.get("REMARK") == null ? "" : hashMap.get("REMARK").toString();

					cs = conn.prepareCall("call USP_S_FORWARD_FRE_MGM_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_TYPE);//V_TYPE 
					cs.setString(2, V_COMP_ID);//V_COMP_ID 
					cs.setString(3, V_USR_ID);//V_USR_ID 
					cs.setString(4, V_BP_CD);//V_BP_CD 
					cs.setString(5, V_YYYYMM);//V_YYYYMM 
					cs.setString(6, V_PORT_CD);//V_PORT_CD 
					cs.setString(7, V_PORT_NM);//V_PORT_NM 
					cs.setString(8, V_FT20);//V_FT20 
					cs.setString(9, V_SHIP1);//V_SHIP1 
					cs.setString(10, V_FT40);//V_FT40 
					cs.setString(11, V_SHIP2);//V_SHIP2
					cs.setString(12, V_REMARK);//V_REMARK 
					cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();
					
					response.setContentType("text/plain; charset=UTF-8");
					PrintWriter pw = response.getWriter();
					pw.print("success");
					pw.flush();
					pw.close();
				}
			} else {
				JSONParser parser = new JSONParser();
				Object obj = parser.parse(jsonData);
				JSONObject jsondata = (JSONObject) obj;
				
				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				String V_PORT_CD = jsondata.get("PORT_CD") == null ? "" : jsondata.get("PORT_CD").toString();
				String V_PORT_NM = jsondata.get("PORT_NM") == null ? "" : jsondata.get("PORT_NM").toString();
				String V_FT20 = jsondata.get("FT20") == null ? "" : jsondata.get("FT20").toString();
				String V_SHIP1 = jsondata.get("SHIP1") == null ? "" : jsondata.get("SHIP1").toString();
				String V_FT40 = jsondata.get("FT40") == null ? "" : jsondata.get("FT40").toString();
				String V_SHIP2 = jsondata.get("SHIP2") == null ? "" : jsondata.get("SHIP2").toString();
				String V_REMARK = jsondata.get("REMARK") == null ? "" : jsondata.get("REMARK").toString();

				cs = conn.prepareCall("call USP_S_FORWARD_FRE_MGM_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_TYPE);//V_TYPE 
				cs.setString(2, V_COMP_ID);//V_COMP_ID 
				cs.setString(3, V_USR_ID);//V_USR_ID 
				cs.setString(4, V_BP_CD);//V_BP_CD 
				cs.setString(5, V_YYYYMM);//V_YYYYMM 
				cs.setString(6, V_PORT_CD);//V_PORT_CD 
				cs.setString(7, V_PORT_NM);//V_PORT_NM 
				cs.setString(8, V_FT20);//V_FT20 
				cs.setString(9, V_SHIP1);//V_SHIP1 
				cs.setString(10, V_FT40);//V_FT40 
				cs.setString(11, V_SHIP2);//V_SHIP2
				cs.setString(12, V_REMARK);//V_REMARK 
				cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();
				
				response.setContentType("text/plain; charset=UTF-8");
				PrintWriter pw = response.getWriter();
				pw.print("success");
				pw.flush();
				pw.close();
			}
		}
			
		else if (V_TYPE.equals("SYNC2")) {
			request.setCharacterEncoding("utf-8");
			String[] findList = { "#", "+", "&", "%", " " };
			String[] replList = { "%23", "%2B", "%26", "%25", "%20" };

			String data = request.getParameter("data");
			data = StringUtils.replaceEach(data, findList, replList);
			String jsonData = URLDecoder.decode(data, "UTF-8");

			if (jsonData.lastIndexOf("},{") > 0) { //배열일경우
				JSONArray jsonAr = (JSONArray) JSONValue.parse(jsonData);

				for (int i = 0; i < jsonAr.size(); i++) {
					HashMap hashMap = (HashMap) jsonAr.get(i);
					V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString();
					V_BP_CD = hashMap.get("BP_CD") == null ? "" : hashMap.get("BP_CD").toString();
					V_YYYYMM = hashMap.get("YYYYMM") == null ? "" : hashMap.get("YYYYMM").toString();
					String V_PORT_CD = hashMap.get("PORT_CD") == null ? "" : hashMap.get("PORT_CD").toString();
					
					cs = conn.prepareCall("call USP_S_FORWARD_FRE_MGM_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_TYPE);//V_TYPE 
					cs.setString(2, V_COMP_ID);//V_COMP_ID 
					cs.setString(3, V_USR_ID);//V_USR_ID 
					cs.setString(4, V_BP_CD);//V_BP_CD 
					cs.setString(5, "");//V_YYYYMM 
					cs.setString(6, V_PORT_CD);//V_PORT_CD 
					cs.setString(7, V_YYYYMM);//V_PORT_NM 
					cs.setString(8, "");//V_FT20 
					cs.setString(9, "");//V_SHIP1 
					cs.setString(10, "");//V_FT40 
					cs.setString(11, "");//V_SHIP2
					cs.setString(12, "");//V_REMARK 
					cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();
					
					response.setContentType("text/plain; charset=UTF-8");
					PrintWriter pw = response.getWriter();
					pw.print("success");
					pw.flush();
					pw.close();
				}
			} else {
				JSONParser parser = new JSONParser();
				Object obj = parser.parse(jsonData);
				JSONObject jsondata = (JSONObject) obj;
				
				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				V_BP_CD = jsondata.get("BP_CD") == null ? "" : jsondata.get("BP_CD").toString();
				V_YYYYMM = jsondata.get("YYYYMM") == null ? "" : jsondata.get("YYYYMM").toString();
				String V_PORT_CD = jsondata.get("PORT_CD") == null ? "" : jsondata.get("PORT_CD").toString();
				
				cs = conn.prepareCall("call USP_S_FORWARD_FRE_MGM_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_TYPE);//V_TYPE 
				cs.setString(2, V_COMP_ID);//V_COMP_ID 
				cs.setString(3, V_USR_ID);//V_USR_ID 
				cs.setString(4, V_BP_CD);//V_BP_CD 
				cs.setString(5, "");//V_YYYYMM 
				cs.setString(6, V_PORT_CD);//V_PORT_CD 
				cs.setString(7, V_YYYYMM);//V_PORT_NM 
				cs.setString(8, "");//V_FT20 
				cs.setString(9, "");//V_SHIP1 
				cs.setString(10, "");//V_FT40 
				cs.setString(11, "");//V_SHIP2
				cs.setString(12, "");//V_REMARK 
				cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();
				
				response.setContentType("text/plain; charset=UTF-8");
				PrintWriter pw = response.getWriter();
				pw.print("success");
				pw.flush();
				pw.close();
			}
		}
			
		else if (V_TYPE.equals("SYNC3")) {
			request.setCharacterEncoding("utf-8");
			String[] findList = { "#", "+", "&", "%", " " };
			String[] replList = { "%23", "%2B", "%26", "%25", "%20" };

			String data = request.getParameter("data");
			data = StringUtils.replaceEach(data, findList, replList);
			String jsonData = URLDecoder.decode(data, "UTF-8");

			if (jsonData.lastIndexOf("},{") > 0) { //배열일경우
				JSONArray jsonAr = (JSONArray) JSONValue.parse(jsonData);

				for (int i = 0; i < jsonAr.size(); i++) {
					HashMap hashMap = (HashMap) jsonAr.get(i);
					V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString();
					V_BP_CD = hashMap.get("BP_CD") == null ? "" : hashMap.get("BP_CD").toString();
					String V_PORT_CD = hashMap.get("PORT_CD") == null ? "" : hashMap.get("PORT_CD").toString();
					String V_PORT_NM = hashMap.get("PORT_NM") == null ? "" : hashMap.get("PORT_NM").toString();
					String V_FT20 = hashMap.get("FT20") == null ? "" : hashMap.get("FT20").toString();
					String V_SHIP1 = hashMap.get("SHIP1") == null ? "" : hashMap.get("SHIP1").toString();
					String V_FT40 = hashMap.get("FT40") == null ? "" : hashMap.get("FT40").toString();
					String V_SHIP2 = hashMap.get("SHIP2") == null ? "" : hashMap.get("SHIP2").toString();
					String V_REMARK = hashMap.get("REMARK") == null ? "" : hashMap.get("REMARK").toString();
					String V_DTL_CD = hashMap.get("DTL_CD") == null ? "" : hashMap.get("DTL_CD").toString();
					String V_BF_DTL_CD = hashMap.get("BF_DTL_CD") == null ? "" : hashMap.get("BF_DTL_CD").toString();

					cs = conn.prepareCall("call USP_S_FORWARD_FRE_MGM_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_TYPE);//V_TYPE 
					cs.setString(2, V_COMP_ID);//V_COMP_ID 
					cs.setString(3, V_USR_ID);//V_USR_ID 
					cs.setString(4, V_BP_CD);//V_BP_CD 
					cs.setString(5, "");//V_YYYYMM 
					cs.setString(6, V_DTL_CD);//V_PORT_CD 
					cs.setString(7, V_BF_DTL_CD);//V_PORT_NM 
					cs.setString(8, "");//V_FT20 
					cs.setString(9, "");//V_SHIP1 
					cs.setString(10, "");//V_FT40 
					cs.setString(11, "");//V_SHIP2
					cs.setString(12, "");//V_REMARK
					cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();
					
					response.setContentType("text/plain; charset=UTF-8");
					PrintWriter pw = response.getWriter();
					pw.print("success");
					pw.flush();
					pw.close();
				}
			} else {
				JSONParser parser = new JSONParser();
				Object obj = parser.parse(jsonData);
				JSONObject jsondata = (JSONObject) obj;
				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				V_BP_CD = jsondata.get("BP_CD") == null ? "" : jsondata.get("BP_CD").toString();
				String V_PORT_CD = jsondata.get("PORT_CD") == null ? "" : jsondata.get("PORT_CD").toString();
				String V_PORT_NM = jsondata.get("PORT_NM") == null ? "" : jsondata.get("PORT_NM").toString();
				String V_FT20 = jsondata.get("FT20") == null ? "" : jsondata.get("FT20").toString();
				String V_SHIP1 = jsondata.get("SHIP1") == null ? "" : jsondata.get("SHIP1").toString();
				String V_FT40 = jsondata.get("FT40") == null ? "" : jsondata.get("FT40").toString();
				String V_SHIP2 = jsondata.get("SHIP2") == null ? "" : jsondata.get("SHIP2").toString();
				String V_REMARK = jsondata.get("REMARK") == null ? "" : jsondata.get("REMARK").toString();
				String V_DTL_CD = jsondata.get("DTL_CD") == null ? "" : jsondata.get("DTL_CD").toString();
				String V_BF_DTL_CD = jsondata.get("BF_DTL_CD") == null ? "" : jsondata.get("BF_DTL_CD").toString();
				
				cs = conn.prepareCall("call USP_S_FORWARD_FRE_MGM_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_TYPE);//V_TYPE 
				cs.setString(2, V_COMP_ID);//V_COMP_ID 
				cs.setString(3, V_USR_ID);//V_USR_ID 
				cs.setString(4, V_BP_CD);//V_BP_CD 
				cs.setString(5, "");//V_YYYYMM 
				cs.setString(6, V_DTL_CD);//V_PORT_CD 
				cs.setString(7, V_BF_DTL_CD);//V_PORT_NM
				cs.setString(8, "");//V_FT20
				cs.setString(9, "");//V_SHIP1
				cs.setString(10, "");//V_FT40
				cs.setString(11, "");//V_SHIP2
				cs.setString(12, "");//V_REMARK
				cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();
				
				response.setContentType("text/plain; charset=UTF-8");
				PrintWriter pw = response.getWriter();
				pw.print("success");
				pw.flush();
				pw.close();
			}
			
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
		if (cs2 != null) try {
			cs2.close();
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