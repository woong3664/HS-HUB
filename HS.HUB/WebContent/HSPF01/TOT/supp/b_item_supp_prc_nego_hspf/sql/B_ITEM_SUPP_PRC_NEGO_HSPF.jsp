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

<%
	request.setCharacterEncoding("utf-8");
	ResultSet rs = null;
	CallableStatement cs = null;
	JSONObject jsonObject = new JSONObject();
	JSONArray jsonArray = new JSONArray();
	JSONObject subObject = null;

	try {
		String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "" : request.getParameter("V_COMP_ID");
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID");
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE");
		String V_BP_NM = request.getParameter("V_BP_NM") == null ? "" : request.getParameter("V_BP_NM").toUpperCase();
		String V_GROUP_TYPE_CD = request.getParameter("V_GROUP_TYPE_CD") == null ? "" : request.getParameter("V_GROUP_TYPE_CD").toUpperCase();
		String V_GROUP_TYPE_DTL_CD = request.getParameter("V_GROUP_TYPE_DTL_CD") == null ? "" : request.getParameter("V_GROUP_TYPE_DTL_CD").toUpperCase();
		String V_NEGO_TYPE = request.getParameter("V_NEGO_TYPE") == null ? "" : request.getParameter("V_NEGO_TYPE").toUpperCase();
		String V_NG_DT_FR = request.getParameter("V_NG_DT_FR") == null ? "" : request.getParameter("V_NG_DT_FR").toUpperCase().substring(0, 10);
		String V_NG_DT_TO = request.getParameter("V_NG_DT_TO") == null ? "" : request.getParameter("V_NG_DT_TO").toUpperCase().substring(0, 10);

		
		if(V_GROUP_TYPE_CD.equals("T")) V_GROUP_TYPE_CD = "";
		if(V_GROUP_TYPE_DTL_CD.equals("T")) V_GROUP_TYPE_DTL_CD = "";
		if(V_NEGO_TYPE.equals("T")) V_NEGO_TYPE = "";
		
		if (V_TYPE.equals("S")) {
			cs = conn.prepareCall("call USP_003_B_ITEM_SUPP_PRC_NEGO_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_USR_ID);//V_USR_ID
			cs.setString(3, V_TYPE);//V_TYPE
			cs.setString(4, V_NG_DT_FR);//V_PO_DT_FR
			cs.setString(5, V_NG_DT_TO);//V_PO_DT_TO
			cs.setString(6, V_NEGO_TYPE);//V_NEGO_TYPE
			cs.setString(7, V_GROUP_TYPE_CD);//V_GROUP_TYPE_CD
			cs.setString(8, V_GROUP_TYPE_DTL_CD);//V_GROUP_TYPE_DTL_CD
			cs.setString(9, "");//V_YYYYMM
			cs.setString(10, V_BP_NM);//V_BP_NM
			cs.setString(11, "");//V_NG_NO
			cs.setString(12, "");//V_NEGO_TYPE2
			cs.setString(13, "");//V_BP_CD
			cs.setString(14, "");//V_PARAM1
			cs.setString(15, "");//V_PARAM2
			cs.registerOutParameter(16, com.tmax.tibero.TbTypes.CURSOR);
			
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(16);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("YYYYMM", rs.getString("YYYYMM"));
				subObject.put("NEGO_TYPE", rs.getString("NEGO_TYPE"));
				subObject.put("NEGO_TYPE2", rs.getString("NEGO_TYPE2"));
				subObject.put("GROUP_TYPE_CD", rs.getString("GROUP_TYPE_CD"));
				subObject.put("GROUP_TYPE_DTL_CD", rs.getString("GROUP_TYPE_DTL_CD"));
				subObject.put("BP_NM", rs.getString("BP_NM"));
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("NG_NO", rs.getString("NG_NO"));
				subObject.put("FILE_CNT", rs.getString("FILE_CNT"));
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
			String V_UPLOAD_NO = "";

			if (jsonData.lastIndexOf("},{") > 0) { //배열일경우
				JSONArray jsonAr = (JSONArray) JSONValue.parse(jsonData);

				for (int i = 0; i < jsonAr.size(); i++) {
					HashMap hashMap = (HashMap) jsonAr.get(i);
					V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString().toUpperCase();
					V_NEGO_TYPE = hashMap.get("NEGO_TYPE") == null ? "" : hashMap.get("NEGO_TYPE").toString().toUpperCase();
					String V_NEGO_TYPE2 = hashMap.get("NEGO_TYPE2") == null ? "" : hashMap.get("NEGO_TYPE2").toString();
					V_GROUP_TYPE_CD = hashMap.get("GROUP_TYPE_CD") == null ? "" : hashMap.get("GROUP_TYPE_CD").toString().toUpperCase();
					V_GROUP_TYPE_DTL_CD = hashMap.get("GROUP_TYPE_DTL_CD") == null ? "" : hashMap.get("GROUP_TYPE_DTL_CD").toString().toUpperCase();
					V_BP_NM = hashMap.get("BP_NM") == null ? "" : hashMap.get("BP_NM").toString().toUpperCase();
					String V_BP_CD = hashMap.get("BP_CD") == null ? "" : hashMap.get("BP_CD").toString();
					String V_NG_NO = hashMap.get("NG_NO") == null ? "" : hashMap.get("NG_NO").toString().toUpperCase();
					String V_YYYYMM = hashMap.get("YYYYMM") == null ? "" : hashMap.get("YYYYMM").toString().toUpperCase().replace("-", "").substring(0, 6);
				
					cs = conn.prepareCall("call USP_003_B_ITEM_SUPP_PRC_NEGO_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID
					cs.setString(2, V_USR_ID);//V_USR_ID
					cs.setString(3, V_TYPE);//V_TYPE
					cs.setString(4, "");//V_DT_FR
					cs.setString(5, "");//V_DT_TO
					cs.setString(6, V_NEGO_TYPE);//V_NEGO_TYPE
					cs.setString(7, V_GROUP_TYPE_CD);//V_GROUP_TYPE_CD
					cs.setString(8, V_GROUP_TYPE_DTL_CD);//V_GROUP_TYPE_DTL_CD
					cs.setString(9, V_YYYYMM);//V_YYYYMM
					cs.setString(10, V_BP_NM);//V_BP_NM
					cs.setString(11, V_NG_NO);//V_NG_NO
					cs.setString(12, V_NEGO_TYPE2);//V_NEGO_TYPE2
					cs.setString(13, V_BP_CD);//V_BP_CD
					cs.setString(14, "");//V_PARAM1
					cs.setString(15, "");//V_PARAM2
					cs.registerOutParameter(16, com.tmax.tibero.TbTypes.CURSOR);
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
				V_NEGO_TYPE = jsondata.get("NEGO_TYPE") == null ? "" : jsondata.get("NEGO_TYPE").toString();
				String V_NEGO_TYPE2 = jsondata.get("NEGO_TYPE2") == null ? "" : jsondata.get("NEGO_TYPE2").toString();
				V_GROUP_TYPE_CD = jsondata.get("GROUP_TYPE_CD") == null ? "" : jsondata.get("GROUP_TYPE_CD").toString();
				V_GROUP_TYPE_DTL_CD = jsondata.get("GROUP_TYPE_DTL_CD") == null ? "" : jsondata.get("GROUP_TYPE_DTL_CD").toString();
				V_BP_NM = jsondata.get("BP_NM") == null ? "" : jsondata.get("BP_NM").toString();
				String V_BP_CD = jsondata.get("BP_CD") == null ? "" : jsondata.get("BP_CD").toString();
				String V_NG_NO = jsondata.get("NG_NO") == null ? "" : jsondata.get("NG_NO").toString().toUpperCase();
				String V_YYYYMM = jsondata.get("YYYYMM") == null ? "" : jsondata.get("YYYYMM").toString().toUpperCase().replace("-", "").substring(0, 6);
				
				cs = conn.prepareCall("call USP_003_B_ITEM_SUPP_PRC_NEGO_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_USR_ID);//V_USR_ID
				cs.setString(3, V_TYPE);//V_TYPE
				cs.setString(4, "");//V_DT_FR
				cs.setString(5, "");//V_DT_TO
				cs.setString(6, V_NEGO_TYPE);//V_NEGO_TYPE
				cs.setString(7, V_GROUP_TYPE_CD);//V_GROUP_TYPE_CD
				cs.setString(8, V_GROUP_TYPE_DTL_CD);//V_GROUP_TYPE_DTL_CD
				cs.setString(9, V_YYYYMM);//V_YYYYMM
				cs.setString(10, V_BP_NM);//V_BP_NM
				cs.setString(11, V_NG_NO);//V_NG_NO
				cs.setString(12, V_NEGO_TYPE2);//V_NEGO_TYPE2
				cs.setString(13, V_BP_CD);//V_BP_CD
				cs.setString(14, "");//V_PARAM1
				cs.setString(15, "");//V_PARAM2
				cs.registerOutParameter(16, com.tmax.tibero.TbTypes.CURSOR);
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


