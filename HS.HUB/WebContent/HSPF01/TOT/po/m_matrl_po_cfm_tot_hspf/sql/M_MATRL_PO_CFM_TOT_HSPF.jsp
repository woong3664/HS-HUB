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
		//String V_ITEM_CD = request.getParameter("V_ITEM_CD") == null ? "" : request.getParameter("V_ITEM_CD").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();
		
		if (V_TYPE.equals("S")) {
			cs = conn.prepareCall("call USP_003_M_MATRL_PO_CFM_TOT_HSPF(?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_BAS_YYMMDD);//V_BAS_YYMMDD			
			cs.setString(4, "");//V_ITEM_CD			
			cs.setString(5, "");//V_MAT_PO_QTY			
			cs.setString(6, "");//V_MAT_PO_PT_QTY			
			cs.setString(7, "");//V_DIR_PO_QTY			
			cs.setString(8, "");//V_DIR_PO_PT_QTY			
			cs.setString(9, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(10);
			while (rs.next()) {
				subObject = new JSONObject();
				//subObject.put("BAS_YYMMDD", rs.getString("BAS_YYMMDD"));
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("BP_NM", rs.getString("BP_NM"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("UNIT", rs.getString("UNIT"));
				subObject.put("SF_ST_QTY", rs.getString("SF_ST_QTY"));
				subObject.put("NET_ST_QTY", rs.getString("NET_ST_QTY"));
				subObject.put("MAT_ST_QTY", rs.getString("MAT_ST_QTY"));
				subObject.put("BF_GR_QTY", rs.getString("BF_GR_QTY"));
				subObject.put("TOT_ST_QTY", rs.getString("TOT_ST_QTY"));
				subObject.put("FT_MAT_QTY", rs.getString("FT_MAT_QTY"));
				subObject.put("FT_DR_QTY", rs.getString("FT_DR_QTY"));
				subObject.put("MAT_PO_QTY", rs.getString("MAT_PO_QTY"));
				subObject.put("MAT_PO_PT_QTY", rs.getString("MAT_PO_PT_QTY"));
				subObject.put("DIR_PO_QTY", rs.getString("DIR_PO_QTY"));
				subObject.put("DIR_PO_PT_QTY", rs.getString("DIR_PO_PT_QTY"));
				//subObject.put("PO_CFM", rs.getString("PO_CFM"));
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

		}  else if (V_TYPE.equals("SYNC")) {
			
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
					
					V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString().toUpperCase();
					//V_BAS_YYMMDD = hashMap.get("BAS_YYMMDD") == null || hashMap.get("BAS_YYMMDD").equals("null")? "" : hashMap.get("BAS_YYMMDD").toString().substring(0, 10);
					String V_ITEM_CD = hashMap.get("ITEM_CD") == null ? "" : hashMap.get("ITEM_CD").toString().toUpperCase();
					String V_MAT_PO_QTY = hashMap.get("MAT_PO_QTY") == null ? "" : hashMap.get("MAT_PO_QTY").toString();
					String V_MAT_PO_PT_QTY = hashMap.get("MAT_PO_PT_QTY") == null ? "" : hashMap.get("MAT_PO_PT_QTY").toString();
					String V_DIR_PO_QTY = hashMap.get("DIR_PO_QTY") == null ? "" : hashMap.get("DIR_PO_QTY").toString();
					String V_DIR_PO_PT_QTY = hashMap.get("DIR_PO_PT_QTY") == null ? "" : hashMap.get("DIR_PO_PT_QTY").toString();
					
					cs = conn.prepareCall("call USP_003_M_MATRL_PO_CFM_TOT_HSPF(?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, V_BAS_YYMMDD);//V_BAS_YYMMDD			
					cs.setString(4, V_ITEM_CD);//V_ITEM_CD			
					cs.setString(5, V_MAT_PO_QTY);//V_MAT_PO_QTY			
					cs.setString(6, V_MAT_PO_PT_QTY);//V_MAT_PO_PT_QTY			
					cs.setString(7, V_DIR_PO_QTY);//V_DIR_PO_QTY			
					cs.setString(8, V_DIR_PO_PT_QTY);//V_DIR_PO_PT_QTY			
					cs.setString(9, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();

				}
			} else {
				JSONObject jsondata = JSONObject.fromObject(jsonData.substring(1,jsonData.length()-1));

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString().toUpperCase();
				//V_BAS_YYMMDD = jsondata.get("BAS_YYMMDD") == null || jsondata.get("BAS_YYMMDD").equals("null")? "" : jsondata.get("BAS_YYMMDD").toString().substring(0, 10);
				String V_ITEM_CD = jsondata.get("ITEM_CD") == null ? "" : jsondata.get("ITEM_CD").toString().toUpperCase();
				String V_MAT_PO_QTY = jsondata.get("MAT_PO_QTY") == null ? "" : jsondata.get("MAT_PO_QTY").toString();
				String V_MAT_PO_PT_QTY = jsondata.get("MAT_PO_PT_QTY") == null ? "" : jsondata.get("MAT_PO_PT_QTY").toString();
				String V_DIR_PO_QTY = jsondata.get("DIR_PO_QTY") == null ? "" : jsondata.get("DIR_PO_QTY").toString();
				String V_DIR_PO_PT_QTY = jsondata.get("DIR_PO_PT_QTY") == null ? "" : jsondata.get("DIR_PO_PT_QTY").toString();
				
				cs = conn.prepareCall("call USP_003_M_MATRL_PO_CFM_TOT_HSPF(?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_BAS_YYMMDD);//V_BAS_YYMMDD			
				cs.setString(4, V_ITEM_CD);//V_ITEM_CD			
				cs.setString(5, V_MAT_PO_QTY);//V_MAT_PO_QTY			
				cs.setString(6, V_MAT_PO_PT_QTY);//V_MAT_PO_PT_QTY			
				cs.setString(7, V_DIR_PO_QTY);//V_DIR_PO_QTY			
				cs.setString(8, V_DIR_PO_PT_QTY);//V_DIR_PO_PT_QTY			
				cs.setString(9, V_USR_ID);//V_USR_ID
				cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();
			}
			
		} else if(V_TYPE.equals("POP_S")) {
			V_TYPE = "S";
			
			cs = conn.prepareCall("call USP_003_M_MATRL_PO_CFM_TOT_HSPF_POP(?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_BAS_YYMMDD);//V_BAS_YYMMDD			
			cs.setString(4, "");//V_ITEM_CD			
			cs.setString(5, "");//V_MAT_FLG_YN			
			cs.setString(6, "");//V_PO_QTY			
			cs.setString(7, "");//V_PO_PT_QTY			
			cs.setString(8, "");//V_HOPE_DLV_DT			
			cs.setString(9, "");//V_REMARK			
			cs.setString(10, "");//V_PO_CFM			
			cs.setString(11, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(12, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(13, "");//V_SL_CD
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(12);
			while (rs.next()) {
				subObject = new JSONObject();
				//subObject.put("BAS_YYMMDD", rs.getString("BAS_YYMMDD"));
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("BP_NM", rs.getString("BP_NM"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("MAT_FLG_YN", rs.getString("MAT_FLG_YN"));
				subObject.put("PO_QTY", rs.getString("PO_QTY"));
				subObject.put("PO_PT_QTY", rs.getString("PO_PT_QTY"));
				subObject.put("HOPE_DLV_DT", rs.getString("HOPE_DLV_DT"));
				subObject.put("PO_CFM", rs.getString("PO_CFM"));
				subObject.put("PO_NO", rs.getString("PO_NO"));
				subObject.put("PO_SEQ", rs.getString("PO_SEQ"));
				subObject.put("SL_CD", rs.getString("SL_CD"));
				subObject.put("SL_NM", rs.getString("SL_NM"));
				subObject.put("REMARK", rs.getString("REMARK"));
				subObject.put("REMARK2", rs.getString("REMARK2"));
				subObject.put("SL_CD", rs.getString("SL_CD"));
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
		
		else if (V_TYPE.equals("POP_SYNC")) {
			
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
					String V_HOPE_DLV_DT = hashMap.get("HOPE_DLV_DT") == null || hashMap.get("HOPE_DLV_DT").equals("null")? "" : hashMap.get("HOPE_DLV_DT").toString().substring(0, 10);
					String V_ITEM_CD = hashMap.get("ITEM_CD") == null ? "" : hashMap.get("ITEM_CD").toString().toUpperCase();
					String V_MAT_FLG_YN = hashMap.get("MAT_FLG_YN") == null ? "" : hashMap.get("MAT_FLG_YN").toString();
					String V_PO_QTY = hashMap.get("PO_QTY") == null ? "" : hashMap.get("PO_QTY").toString();
					String V_PO_PT_QTY = hashMap.get("PO_PT_QTY") == null ? "" : hashMap.get("PO_PT_QTY").toString();
					String V_REMARK2 = hashMap.get("REMARK2") == null ? "" : hashMap.get("REMARK2").toString();
					String V_PO_CFM = hashMap.get("PO_CFM") == null ? "" : hashMap.get("PO_CFM").toString();
					String V_SL_CD = hashMap.get("SL_CD") == null ? "" : hashMap.get("SL_CD").toString();
					
					cs = conn.prepareCall("call USP_003_M_MATRL_PO_CFM_TOT_HSPF_POP(?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, V_BAS_YYMMDD);//V_BAS_YYMMDD			
					cs.setString(4, V_ITEM_CD);//V_ITEM_CD			
					cs.setString(5, V_MAT_FLG_YN);//V_MAT_FLG_YN			
					cs.setString(6, V_PO_QTY);//V_PO_QTY			
					cs.setString(7, V_PO_PT_QTY);//V_PO_PT_QTY			
					cs.setString(8, V_HOPE_DLV_DT);//V_HOPE_DLV_DT			
					cs.setString(9, V_REMARK2);//V_REMARK			
					cs.setString(10, V_PO_CFM);//V_PO_CFM			
					cs.setString(11, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(12, com.tmax.tibero.TbTypes.CURSOR);
					cs.setString(13, V_SL_CD);//V_SL_CD
					cs.executeQuery();

				}
			} else {
				JSONObject jsondata = JSONObject.fromObject(jsonData);

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString().toUpperCase();
				String V_HOPE_DLV_DT = jsondata.get("HOPE_DLV_DT") == null || jsondata.get("HOPE_DLV_DT").equals("null")? "" : jsondata.get("HOPE_DLV_DT").toString().substring(0, 10);
				String V_ITEM_CD = jsondata.get("ITEM_CD") == null ? "" : jsondata.get("ITEM_CD").toString().toUpperCase();
				String V_MAT_FLG_YN = jsondata.get("MAT_FLG_YN") == null ? "" : jsondata.get("MAT_FLG_YN").toString();
				String V_PO_QTY = jsondata.get("PO_QTY") == null ? "" : jsondata.get("PO_QTY").toString();
				String V_PO_PT_QTY = jsondata.get("PO_PT_QTY") == null ? "" : jsondata.get("PO_PT_QTY").toString();
				String V_REMARK2 = jsondata.get("REMARK2") == null ? "" : jsondata.get("REMARK2").toString();
				String V_PO_CFM = jsondata.get("PO_CFM") == null ? "" : jsondata.get("PO_CFM").toString();
				String V_SL_CD = jsondata.get("SL_CD") == null ? "" : jsondata.get("SL_CD").toString();
				
				cs = conn.prepareCall("call USP_003_M_MATRL_PO_CFM_TOT_HSPF_POP(?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_BAS_YYMMDD);//V_BAS_YYMMDD			
				cs.setString(4, V_ITEM_CD);//V_ITEM_CD			
				cs.setString(5, V_MAT_FLG_YN);//V_MAT_FLG_YN			
				cs.setString(6, V_PO_QTY);//V_PO_QTY			
				cs.setString(7, V_PO_PT_QTY);//V_PO_PT_QTY			
				cs.setString(8, V_HOPE_DLV_DT);//V_HOPE_DLV_DT			
				cs.setString(9, V_REMARK2);//V_REMARK			
				cs.setString(10, V_PO_CFM);//V_PO_CFM			
				cs.setString(11, V_USR_ID);//V_USR_ID
				cs.registerOutParameter(12, com.tmax.tibero.TbTypes.CURSOR);
				cs.setString(13, V_SL_CD);//V_SL_CD
				cs.executeQuery();
			}
			
		}
		else if (V_TYPE.substring(0, 7).equals("POP_CFM")) {
			
			String V_TYPE2 = "CHECK";
			
			cs = conn.prepareCall("call USP_003_M_MATRL_PO_CFM_TOT_HSPF_POP(?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE2);//V_TYPE
			cs.setString(3, V_BAS_YYMMDD);//V_BAS_YYMMDD			
			cs.setString(4, "");//V_ITEM_CD			
			cs.setString(5, "");//V_MAT_FLG_YN			
			cs.setString(6, "");//V_PO_QTY			
			cs.setString(7, "");//V_PO_PT_QTY			
			cs.setString(8, "");//V_HOPE_DLV_DT			
			cs.setString(9, "");//V_REMARK			
			cs.setString(10, "");//V_PO_CFM			
			cs.setString(11, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(12, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(13, "");//V_SL_CD
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(12);
			
			String error_flag = "F";
			while (rs.next()) {
				subObject = new JSONObject();
				if(rs.getString("ERROR_YN").equals("Y")) {
					error_flag = "T";
					//subObject.put("ERROR_YN", rs.getString("ERROR_YN"));
					subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
					subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
					jsonArray.add(subObject);
				}
			}
			
			if (error_flag.equals("F")) {
				
				if (V_TYPE.equals("POP_CFM_Y"))
					V_TYPE = "D";
				else
					V_TYPE = "CF";
					
				cs = conn.prepareCall("call USP_003_M_MATR_TRANS_PO_HSPF(?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_BAS_YYMMDD);//V_BAS_YYMMDD				
				cs.setString(4, V_USR_ID);//V_USR_ID
				cs.executeQuery();				
			}
			
			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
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


