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

<%
	request.setCharacterEncoding("utf-8");
	ResultSet rs = null;
	CallableStatement cs = null;
	JSONObject jsonObject = new JSONObject();
	JSONArray jsonArray = new JSONArray();
	JSONObject subObject = null;

	try {
		String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "" : request.getParameter("V_COMP_ID");
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE");
		String V_BAS_YYMMDD = request.getParameter("V_BAS_YYMMDD") == null ? "" : request.getParameter("V_BAS_YYMMDD").toString().substring(0, 10);
		String V_ITEM_CD = request.getParameter("V_ITEM_CD") == null ? "" : request.getParameter("V_ITEM_CD").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();
		
		if (V_TYPE.equals("S")) {
			cs = conn.prepareCall("call USP_003_M_MATRL_PO_UPLD_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_BAS_YYMMDD);//V_BAS_YYMMDD			
			cs.setString(4, "");//V_ITEM_CD			
			cs.setString(5, "");//V_MAT_ST_QTY			
			cs.setString(6, "");//V_NET_ST_QTY			
			cs.setString(7, "");//V_MAT_CA_QTY			
			cs.setString(8, "");//V_NET_CA_QTY
			cs.setString(9, "");//V_SF_ST_QTY
			cs.setString(10, "");//V_CFM_YN
			cs.setString(11, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(12, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(12);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("BAS_YYMMDD", rs.getString("BAS_YYMMDD"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("MAT_ST_QTY", rs.getString("MAT_ST_QTY"));
				subObject.put("NET_ST_QTY", rs.getString("NET_ST_QTY"));
				subObject.put("MAT_CA_QTY", rs.getString("MAT_CA_QTY"));
				subObject.put("NET_CA_QTY", rs.getString("NET_CA_QTY"));
				subObject.put("SF_ST_QTY", rs.getString("SF_ST_QTY"));
				subObject.put("CFM_YN", rs.getString("CFM_YN"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("CF")) {
			request.setCharacterEncoding("utf-8");
			String[] findList = { "#", "+", "&", "%", " " };
			String[] replList = { "%23", "%2B", "%26", "%25", "%20" };

			String data = request.getParameter("V_DATA");
			data = StringUtils.replaceEach(data, findList, replList);
			String jsonData = URLDecoder.decode(data, "UTF-8");

			if (jsonData.lastIndexOf("},{") > 0) { //배열일경우
				JSONArray jsonAr = (JSONArray) JSONValue.parse(jsonData);

				for (int i = 0; i < jsonAr.size(); i++) {
					HashMap hashMap = (HashMap) jsonAr.get(i);
					
					//V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString().toUpperCase();
					//V_BAS_YYMMDD = hashMap.get("BAS_YYMMDD") == null || hashMap.get("BAS_YYMMDD").equals("null")? "" : hashMap.get("BAS_YYMMDD").toString().substring(0, 10);
					V_ITEM_CD = hashMap.get("ITEM_CD") == null ? "" : hashMap.get("ITEM_CD").toString().toUpperCase();
					
					cs = conn.prepareCall("call USP_003_M_MATRL_PO_UPLD_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, V_BAS_YYMMDD);//V_BAS_YYMMDD			
					cs.setString(4, V_ITEM_CD);//V_ITEM_CD			
					cs.setString(5, "");//V_MAT_ST_QTY			
					cs.setString(6, "");//V_NET_ST_QTY			
					cs.setString(7, "");//V_MAT_CA_QTY			
					cs.setString(8, "");//V_NET_CA_QTY
					cs.setString(9, "");//V_SF_ST_QTY
					cs.setString(10, "");//V_CFM_YN
					cs.setString(11, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(12, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();
				}
			}
			else {
				JSONObject jsondata = JSONObject.fromObject(jsonData.substring(1,jsonData.length()-1));
				
				//V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString().toUpperCase();
				//V_BAS_YYMMDD = jsondata.get("BAS_YYMMDD") == null || jsondata.get("BAS_YYMMDD").equals("null")? "" : jsondata.get("BAS_YYMMDD").toString().substring(0, 10);
				V_ITEM_CD = jsondata.get("ITEM_CD") == null ? "" : jsondata.get("ITEM_CD").toString().toUpperCase();
				
				cs = conn.prepareCall("call USP_003_M_MATRL_PO_UPLD_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_BAS_YYMMDD);//V_BAS_YYMMDD			
				cs.setString(4, V_ITEM_CD);//V_ITEM_CD			
				cs.setString(5, "");//V_MAT_ST_QTY			
				cs.setString(6, "");//V_NET_ST_QTY			
				cs.setString(7, "");//V_MAT_CA_QTY			
				cs.setString(8, "");//V_NET_CA_QTY
				cs.setString(9, "");//V_SF_ST_QTY
				cs.setString(10, "");//V_CFM_YN
				cs.setString(11, V_USR_ID);//V_USR_ID
				cs.registerOutParameter(12, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();
			}
		}
		else if (V_TYPE.equals("SYNC")) {
			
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
					
					V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString().toUpperCase();
					//V_BAS_YYMMDD = hashMap.get("BAS_YYMMDD") == null || hashMap.get("BAS_YYMMDD").equals("null")? "" : hashMap.get("BAS_YYMMDD").toString().substring(0, 10);
					V_ITEM_CD = hashMap.get("ITEM_CD") == null ? "" : hashMap.get("ITEM_CD").toString().toUpperCase();
					String V_MAT_ST_QTY = hashMap.get("MAT_ST_QTY") == null ? "" : hashMap.get("MAT_ST_QTY").toString();
					String V_NET_ST_QTY = hashMap.get("NET_ST_QTY") == null ? "" : hashMap.get("NET_ST_QTY").toString();
					String V_MAT_CA_QTY = hashMap.get("MAT_CA_QTY") == null ? "" : hashMap.get("MAT_CA_QTY").toString();
					String V_NET_CA_QTY = hashMap.get("NET_CA_QTY") == null ? "" : hashMap.get("NET_CA_QTY").toString();
					String V_SF_ST_QTY = hashMap.get("SF_ST_QTY") == null ? "" : hashMap.get("SF_ST_QTY").toString();
					String V_CFM_YN = hashMap.get("CFM_YN") == null || hashMap.get("CFM_YN").equals("null") ? "" : hashMap.get("CFM_YN").toString().toUpperCase();

					cs = conn.prepareCall("call USP_003_M_MATRL_PO_UPLD_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, V_BAS_YYMMDD);//V_BAS_YYMMDD			
					cs.setString(4, V_ITEM_CD);//V_ITEM_CD			
					cs.setString(5, V_MAT_ST_QTY);//V_MAT_ST_QTY			
					cs.setString(6, V_NET_ST_QTY);//V_NET_ST_QTY			
					cs.setString(7, V_MAT_CA_QTY);//V_MAT_CA_QTY			
					cs.setString(8, V_NET_CA_QTY);//V_NET_CA_QTY
					cs.setString(9, V_SF_ST_QTY);//V_SF_ST_QTY
					cs.setString(10, V_CFM_YN);//V_CFM_YN
					cs.setString(11, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(12, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();

				}
			} else {
				JSONObject jsondata = JSONObject.fromObject(jsonData);

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString().toUpperCase();
				//V_BAS_YYMMDD = jsondata.get("BAS_YYMMDD") == null || jsondata.get("BAS_YYMMDD").equals("null")? "" : jsondata.get("BAS_YYMMDD").toString().substring(0, 10);
				V_ITEM_CD = jsondata.get("ITEM_CD") == null ? "" : jsondata.get("ITEM_CD").toString().toUpperCase();
				String V_MAT_ST_QTY = jsondata.get("MAT_ST_QTY") == null ? "" : jsondata.get("MAT_ST_QTY").toString();
				String V_NET_ST_QTY = jsondata.get("NET_ST_QTY") == null ? "" : jsondata.get("NET_ST_QTY").toString();
				String V_MAT_CA_QTY = jsondata.get("MAT_CA_QTY") == null ? "" : jsondata.get("MAT_CA_QTY").toString();
				String V_NET_CA_QTY = jsondata.get("NET_CA_QTY") == null ? "" : jsondata.get("NET_CA_QTY").toString();
				String V_SF_ST_QTY = jsondata.get("SF_ST_QTY") == null ? "" : jsondata.get("SF_ST_QTY").toString();
				String V_CFM_YN = jsondata.get("CFM_YN") == null || jsondata.get("CFM_YN").equals("null") ? "" : jsondata.get("CFM_YN").toString().toUpperCase();

				cs = conn.prepareCall("call USP_003_M_MATRL_PO_UPLD_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_BAS_YYMMDD);//V_BAS_YYMMDD			
				cs.setString(4, V_ITEM_CD);//V_ITEM_CD			
				cs.setString(5, V_MAT_ST_QTY);//V_MAT_ST_QTY			
				cs.setString(6, V_NET_ST_QTY);//V_NET_ST_QTY			
				cs.setString(7, V_MAT_CA_QTY);//V_MAT_CA_QTY			
				cs.setString(8, V_NET_CA_QTY);//V_NET_CA_QTY
				cs.setString(9, V_SF_ST_QTY);//V_SF_ST_QTY
				cs.setString(10, V_CFM_YN);//V_CFM_YN
				cs.setString(11, V_USR_ID);//V_USR_ID
				cs.registerOutParameter(12, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();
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


