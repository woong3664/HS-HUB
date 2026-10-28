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
		String V_DOC_TYPE = request.getParameter("V_DOC_TYPE") == null ? "" : request.getParameter("V_DOC_TYPE").toUpperCase();
		String V_S_BP_CD = request.getParameter("V_S_BP_CD") == null ? "" : request.getParameter("V_S_BP_CD");
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();
		
		if(V_DOC_TYPE.equals("T")) {
			V_DOC_TYPE = "";
		}
		
		if (V_TYPE.equals("S") || V_TYPE.equals("S_INV")) {
 			cs = conn.prepareCall("call USP_B_S_INV_DOC_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_S_BP_CD);//V_S_BP_CD			
			cs.setString(4, V_DOC_TYPE);//V_DOC_TYPE			
			cs.setString(5, "");//V_CONT_NO_YN			
			cs.setString(6, "");//V_MAT_CD_YN			
			cs.setString(7, "");//V_LOT_NO_YN			
			cs.setString(8, "");//V_BL_NO_YN
			cs.setString(9, "");//V_PAL_KG_YN
			cs.setString(10, "");//V_PAL_EA_YN
			cs.setString(11, "");//V_PAL_TYPE_YN
			cs.setString(12, "");//V_PART_NO_YN
			cs.setString(13, "");//V_CONT_TYPE_YN
			cs.setString(14, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(15, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(15);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("DOC_TYPE", rs.getString("DOC_TYPE"));
				subObject.put("CONT_NO_YN", rs.getString("CONT_NO_YN"));
				subObject.put("MAT_CD_YN", rs.getString("MAT_CD_YN"));
				subObject.put("LOT_NO_YN", rs.getString("LOT_NO_YN"));
				subObject.put("BL_NO_YN", rs.getString("BL_NO_YN"));
				subObject.put("PAL_KG_YN", rs.getString("PAL_KG_YN"));
				subObject.put("PAL_EA_YN", rs.getString("PAL_EA_YN"));
				subObject.put("PAL_TYPE_YN", rs.getString("PAL_TYPE_YN"));
				subObject.put("PART_NO_YN", rs.getString("PART_NO_YN"));
				subObject.put("CONT_TYPE_YN", rs.getString("CONT_TYPE_YN"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close(); 

		}else if (V_TYPE.equals("S1")){
			cs = conn.prepareCall("call USP_B_S_VAT_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			
			cs.setString(1, V_TYPE);//V_TYPE
			cs.setString(2, V_COMP_ID);//V_COMP_ID
			cs.setString(3, V_S_BP_CD);//V_S_BP_CD			
			cs.setString(4, "");//V_DOC_TYPE			
			cs.setString(5, "");//V_CONT_NO_YN			
			cs.setString(6, "");//V_MAT_CD_YN			
			cs.setString(7, "");//V_LOT_NO_YN			
			cs.setString(8, "");//V_BL_NO_YN
			cs.setString(9, "");//V_PAL_KG_YN
			cs.setString(10, "");//V_PAL_EA_YN
			cs.setString(11, "");//V_PAL_TYPE_YN
			cs.setString(12, "");//V_PART_NO_YN
			cs.setString(13, "");//V_CONT_TYPE_YN
			cs.setString(14, "");
			cs.setString(15, "");
			cs.setString(16, "");
			cs.setString(17, "");
			cs.setString(18, "");
			cs.setString(19, "");
			cs.setString(20, "");
			cs.setString(21, "");
			cs.setString(22, "");
			cs.setString(23, "");
			cs.setString(24, "");
			cs.setString(25, "");
			cs.setString(26, "");
			cs.setString(27, "");
			cs.setString(28, "");
			cs.setString(29, "");
			cs.setString(30, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(31, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(31);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("COMP_ID",rs.getString("COMP_ID"));
				subObject.put("BP_CD",rs.getString("BP_CD"));
				subObject.put("OCEANAIR_YN",rs.getString("OCEANAIR_YN"));
				subObject.put("BAF_YN",rs.getString("BAF_YN"));
				subObject.put("LSS_YN",rs.getString("LSS_YN"));
				subObject.put("THCCGC_YN",rs.getString("THCCGC_YN"));
				subObject.put("DOCUM_YN",rs.getString("DOCUM_YN"));
				subObject.put("AMEND_YN",rs.getString("AMEND_YN"));
				subObject.put("SEAL_YN",rs.getString("SEAL_YN"));
				subObject.put("AMS_YN",rs.getString("AMS_YN"));
				subObject.put("CFS_AIR_YN",rs.getString("CFS_AIR_YN"));
				subObject.put("SHORING_YN",rs.getString("SHORING_YN"));
				subObject.put("HAND_YN",rs.getString("HAND_YN"));
				subObject.put("STORAGE_YN",rs.getString("STORAGE_YN"));
				subObject.put("SHUTTLE_YN",rs.getString("SHUTTLE_YN"));
				subObject.put("TRUCK_YN",rs.getString("TRUCK_YN"));
				subObject.put("VGM_YN",rs.getString("VGM_YN"));
				subObject.put("AIR_YN",rs.getString("AIR_YN"));
				subObject.put("FUMIGATION_YN",rs.getString("FUMIGATION_YN"));
				subObject.put("DESTTRUCK_YN",rs.getString("DESTTRUCK_YN"));
				subObject.put("TRANSMISSION_YN",rs.getString("TRANSMISSION_YN"));
				subObject.put("BL_YN",rs.getString("BL_YN"));
				subObject.put("CUSTOMSC_YN",rs.getString("CUSTOMSC_YN"));
				subObject.put("ISPS_YN",rs.getString("ISPS_YN"));
				subObject.put("DEST_THC_YN",rs.getString("DEST_THC_YN"));
				subObject.put("CLEAN_YN",rs.getString("CLEAN_YN"));
				subObject.put("OTC_YN",rs.getString("OTC_YN"));
				subObject.put("WHF_YN",rs.getString("WHF_YN"));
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
					V_S_BP_CD = hashMap.get("BP_CD") == null ? "" : hashMap.get("BP_CD").toString();
					V_DOC_TYPE = hashMap.get("DOC_TYPE") == null ? "" : hashMap.get("DOC_TYPE").toString().toUpperCase();
					String V_CONT_NO_YN = hashMap.get("CONT_NO_YN") == null ? "" : hashMap.get("CONT_NO_YN").toString();
					String V_MAT_CD_YN = hashMap.get("MAT_CD_YN") == null ? "" : hashMap.get("MAT_CD_YN").toString();
					String V_LOT_NO_YN = hashMap.get("LOT_NO_YN") == null ? "" : hashMap.get("LOT_NO_YN").toString();
					String V_BL_NO_YN = hashMap.get("BL_NO_YN") == null ? "" : hashMap.get("BL_NO_YN").toString();
					String V_PAL_KG_YN = hashMap.get("PAL_KG_YN") == null ? "" : hashMap.get("PAL_KG_YN").toString();
					String V_PAL_EA_YN = hashMap.get("PAL_EA_YN") == null ? "" : hashMap.get("PAL_EA_YN").toString();
					String V_PAL_TYPE_YN = hashMap.get("PAL_TYPE_YN") == null ? "" : hashMap.get("PAL_TYPE_YN").toString();
					String V_PART_NO_YN = hashMap.get("PART_NO_YN") == null ? "" : hashMap.get("PART_NO_YN").toString();
					String V_CONT_TYPE_YN = hashMap.get("CONT_TYPE_YN") == null ? "" : hashMap.get("CONT_TYPE_YN").toString();

					cs = conn.prepareCall("call USP_B_S_INV_DOC_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, V_S_BP_CD);//V_S_BP_CD			
					cs.setString(4, V_DOC_TYPE);//V_DOC_TYPE			
					cs.setString(5, V_CONT_NO_YN);//V_CONT_NO_YN			
					cs.setString(6, V_MAT_CD_YN);//V_MAT_CD_YN			
					cs.setString(7, V_LOT_NO_YN);//V_LOT_NO_YN			
					cs.setString(8, V_BL_NO_YN);//V_BL_NO_YN
					cs.setString(9, V_PAL_KG_YN);//V_PAL_KG_YN
					cs.setString(10, V_PAL_EA_YN);//V_PAL_EA_YN
					cs.setString(11, V_PAL_TYPE_YN);//V_PAL_TYPE_YN
					cs.setString(12, V_PART_NO_YN);//V_PART_NO_YN
					cs.setString(13, V_CONT_TYPE_YN);//V_CONT_TYPE_YN
					cs.setString(14, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(15, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();

				}
			} else {
				JSONObject jsondata = JSONObject.fromObject(jsonData);

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString().toUpperCase();
				V_S_BP_CD = jsondata.get("BP_CD") == null ? "" : jsondata.get("BP_CD").toString();
				V_DOC_TYPE = jsondata.get("DOC_TYPE") == null ? "" : jsondata.get("DOC_TYPE").toString().toUpperCase();
				String V_CONT_NO_YN = jsondata.get("CONT_NO_YN") == null ? "" : jsondata.get("CONT_NO_YN").toString();
				String V_MAT_CD_YN = jsondata.get("MAT_CD_YN") == null ? "" : jsondata.get("MAT_CD_YN").toString();
				String V_LOT_NO_YN = jsondata.get("LOT_NO_YN") == null ? "" : jsondata.get("LOT_NO_YN").toString();
				String V_BL_NO_YN = jsondata.get("BL_NO_YN") == null ? "" : jsondata.get("BL_NO_YN").toString();
				String V_PAL_KG_YN = jsondata.get("PAL_KG_YN") == null ? "" : jsondata.get("PAL_KG_YN").toString();
				String V_PAL_EA_YN = jsondata.get("PAL_EA_YN") == null ? "" : jsondata.get("PAL_EA_YN").toString();
				String V_PAL_TYPE_YN = jsondata.get("PAL_TYPE_YN") == null ? "" : jsondata.get("PAL_TYPE_YN").toString();
				String V_PART_NO_YN = jsondata.get("PART_NO_YN") == null ? "" : jsondata.get("PART_NO_YN").toString();
				String V_CONT_TYPE_YN = jsondata.get("CONT_TYPE_YN") == null ? "" : jsondata.get("CONT_TYPE_YN").toString();

				cs = conn.prepareCall("call USP_B_S_INV_DOC_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_S_BP_CD);//V_S_BP_CD			
				cs.setString(4, V_DOC_TYPE);//V_DOC_TYPE			
				cs.setString(5, V_CONT_NO_YN);//V_CONT_NO_YN			
				cs.setString(6, V_MAT_CD_YN);//V_MAT_CD_YN			
				cs.setString(7, V_LOT_NO_YN);//V_LOT_NO_YN			
				cs.setString(8, V_BL_NO_YN);//V_BL_NO_YN
				cs.setString(9, V_PAL_KG_YN);//V_PAL_KG_YN
				cs.setString(10, V_PAL_EA_YN);//V_PAL_EA_YN
				cs.setString(11, V_PAL_TYPE_YN);//V_PAL_TYPE_YN
				cs.setString(12, V_PART_NO_YN);//V_PART_NO_YN
				cs.setString(13, V_CONT_TYPE_YN);//V_CONT_TYPE_YN
				cs.setString(14, V_USR_ID);//V_USR_ID
				cs.registerOutParameter(15, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();
			}
			
		}
		else if(V_TYPE.equals("SYNC1")){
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
					V_S_BP_CD = hashMap.get("BP_CD") == null ? "" : hashMap.get("BP_CD").toString();
					String V_OCEANAIR_YN = hashMap.get("OCEANAIR_YN") == null ?"": hashMap.get("OCEANAIR_YN").toString();
					String V_BAF_YN = hashMap.get("BAF_YN") == null ?"": hashMap.get("BAF_YN").toString();
					String V_LSS_YN = hashMap.get("LSS_YN") == null ?"": hashMap.get("LSS_YN").toString();
					String V_THCCGC_YN = hashMap.get("THCCGC_YN") == null ?"": hashMap.get("THCCGC_YN").toString();
					String V_DOCUM_YN = hashMap.get("DOCUM_YN") == null ?"": hashMap.get("DOCUM_YN").toString();
					String V_AMEND_YN = hashMap.get("AMEND_YN") == null ?"": hashMap.get("AMEND_YN").toString();
					String V_SEAL_YN = hashMap.get("SEAL_YN") == null ?"": hashMap.get("SEAL_YN").toString();
					String V_AMS_YN = hashMap.get("AMS_YN") == null ?"": hashMap.get("AMS_YN").toString();
					String V_CFS_AIR_YN = hashMap.get("CFS_AIR_YN") == null ?"": hashMap.get("CFS_AIR_YN").toString();
					String V_SHORING_YN = hashMap.get("SHORING_YN") == null ?"": hashMap.get("SHORING_YN").toString();
					String V_HAND_YN = hashMap.get("HAND_YN") == null ?"": hashMap.get("HAND_YN").toString();
					String V_STORAGE_YN = hashMap.get("STORAGE_YN") == null ?"": hashMap.get("STORAGE_YN").toString();
					String V_SHUTTLE_YN = hashMap.get("SHUTTLE_YN") == null ?"": hashMap.get("SHUTTLE_YN").toString();
					String V_TRUCK_YN = hashMap.get("TRUCK_YN") == null ?"": hashMap.get("TRUCK_YN").toString();
					String V_VGM_YN = hashMap.get("VGM_YN") == null ?"": hashMap.get("VGM_YN").toString();
					String V_AIR_YN = hashMap.get("AIR_YN") == null ?"": hashMap.get("AIR_YN").toString();
					String V_FUMIGATION_YN  = hashMap.get("FUMIGATION_YN") == null ?"": hashMap.get("FUMIGATION_YN").toString();
					String V_DESTTRUCK_YN = hashMap.get("DESTTRUCK_YN") == null ?"": hashMap.get("DESTTRUCK_YN").toString();
					String V_TRANSMISSION_YN  = hashMap.get("TRANSMISSION_YN") == null ?"": hashMap.get("TRANSMISSION_YN").toString();
					String V_BL_YN = hashMap.get("BL_YN") == null ?"": hashMap.get("BL_YN").toString();
					String V_CUSTOMSC_YN = hashMap.get("CUSTOMSC_YN") == null ?"": hashMap.get("CUSTOMSC_YN").toString();
					String V_ISPS_YN = hashMap.get("ISPS_YN") == null ?"": hashMap.get("ISPS_YN").toString();
					String V_DEST_THC_YN = hashMap.get("DEST_THC_YN") == null ?"": hashMap.get("DEST_THC_YN").toString();
					String V_CLEAN_YN = hashMap.get("CLEAN_YN") == null ?"": hashMap.get("CLEAN_YN").toString();
					String V_OTC_YN = hashMap.get("OTC_YN") == null ?"": hashMap.get("OTC_YN").toString();
					String V_WHF_YN = hashMap.get("WHF_YN") == null ?"": hashMap.get("WHF_YN").toString();

					cs = conn.prepareCall("call USP_B_S_VAT_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_TYPE);//V_TYPE
					cs.setString(2, V_COMP_ID);//V_COMP_ID
					cs.setString(3, V_S_BP_CD);//V_S_BP_CD
					cs.setString(4, V_OCEANAIR_YN);
					cs.setString(5, V_BAF_YN);
					cs.setString(6, V_LSS_YN);
					cs.setString(7, V_THCCGC_YN);
					cs.setString(8, V_DOCUM_YN);
					cs.setString(9, V_AMEND_YN);
					cs.setString(10, V_SEAL_YN);
					cs.setString(11, V_AMS_YN);
					cs.setString(12, V_CFS_AIR_YN);
					cs.setString(13, V_SHORING_YN);
					cs.setString(14, V_HAND_YN);
					cs.setString(15, V_STORAGE_YN);
					cs.setString(16, V_SHUTTLE_YN);
					cs.setString(17, V_TRUCK_YN);
					cs.setString(18, V_VGM_YN);
					cs.setString(19, V_AIR_YN);
					cs.setString(20, V_FUMIGATION_YN);
					cs.setString(21, V_DESTTRUCK_YN);
					cs.setString(22, V_TRANSMISSION_YN);
					cs.setString(23, V_BL_YN);
					cs.setString(24, V_CUSTOMSC_YN);
					cs.setString(25, V_ISPS_YN);
					cs.setString(26, V_DEST_THC_YN);
					cs.setString(27, V_CLEAN_YN);
					cs.setString(28, V_OTC_YN);
					cs.setString(29, V_WHF_YN);
					cs.setString(30, V_USR_ID);//V_USR_ID
					
					cs.registerOutParameter(31, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();

				}
			} else {
				JSONObject jsondata = JSONObject.fromObject(jsonData);

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString().toUpperCase();
				V_S_BP_CD = jsondata.get("BP_CD") == null ? "" : jsondata.get("BP_CD").toString();
				String V_OCEANAIR_YN = jsondata.get("OCEANAIR_YN") == null ?"": jsondata.get("OCEANAIR_YN").toString();
				String V_BAF_YN = jsondata.get("BAF_YN") == null ?"": jsondata.get("BAF_YN").toString();
				String V_LSS_YN = jsondata.get("LSS_YN") == null ?"": jsondata.get("LSS_YN").toString();
				String V_THCCGC_YN = jsondata.get("THCCGC_YN") == null ?"": jsondata.get("THCCGC_YN").toString();
				String V_DOCUM_YN = jsondata.get("DOCUM_YN") == null ?"": jsondata.get("DOCUM_YN").toString();
				String V_AMEND_YN = jsondata.get("AMEND_YN") == null ?"": jsondata.get("AMEND_YN").toString();
				String V_SEAL_YN = jsondata.get("SEAL_YN") == null ?"": jsondata.get("SEAL_YN").toString();
				String V_AMS_YN = jsondata.get("AMS_YN") == null ?"": jsondata.get("AMS_YN").toString();
				String V_CFS_AIR_YN = jsondata.get("CFS_AIR_YN") == null ?"": jsondata.get("CFS_AIR_YN").toString();
				String V_SHORING_YN = jsondata.get("SHORING_YN") == null ?"": jsondata.get("SHORING_YN").toString();
				String V_HAND_YN = jsondata.get("HAND_YN") == null ?"": jsondata.get("HAND_YN").toString();
				String V_STORAGE_YN = jsondata.get("STORAGE_YN") == null ?"": jsondata.get("STORAGE_YN").toString();
				String V_SHUTTLE_YN = jsondata.get("SHUTTLE_YN") == null ?"": jsondata.get("SHUTTLE_YN").toString();
				String V_TRUCK_YN = jsondata.get("TRUCK_YN") == null ?"": jsondata.get("TRUCK_YN").toString();
				String V_VGM_YN = jsondata.get("VGM_YN") == null ?"": jsondata.get("VGM_YN").toString();
				String V_AIR_YN = jsondata.get("AIR_YN") == null ?"": jsondata.get("AIR_YN").toString();
				String V_FUMIGATION_YN  = jsondata.get("FUMIGATION_YN") == null ?"": jsondata.get("FUMIGATION_YN").toString();
				String V_DESTTRUCK_YN = jsondata.get("DESTTRUCK_YN") == null ?"": jsondata.get("DESTTRUCK_YN").toString();
				String V_TRANSMISSION_YN  = jsondata.get("TRANSMISSION_YN") == null ?"": jsondata.get("TRANSMISSION_YN").toString();
				String V_BL_YN = jsondata.get("BL_YN") == null ?"": jsondata.get("BL_YN").toString();
				String V_CUSTOMSC_YN = jsondata.get("CUSTOMSC_YN") == null ?"": jsondata.get("CUSTOMSC_YN").toString();
				String V_ISPS_YN = jsondata.get("ISPS_YN") == null ?"": jsondata.get("ISPS_YN").toString();
				String V_DEST_THC_YN = jsondata.get("DEST_THC_YN") == null ?"": jsondata.get("DEST_THC_YN").toString();
				String V_CLEAN_YN = jsondata.get("CLEAN_YN") == null ?"": jsondata.get("CLEAN_YN").toString();
				String V_OTC_YN = jsondata.get("OTC_YN") == null ?"": jsondata.get("OTC_YN").toString();
				String V_WHF_YN = jsondata.get("WHF_YN") == null ?"": jsondata.get("WHF_YN").toString();

				cs = conn.prepareCall("call USP_B_S_VAT_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_TYPE);//V_TYPE
				cs.setString(2, V_COMP_ID);//V_COMP_ID
				cs.setString(3, V_S_BP_CD);//V_S_BP_CD
				cs.setString(4, V_OCEANAIR_YN);
				cs.setString(5, V_BAF_YN);
				cs.setString(6, V_LSS_YN);
				cs.setString(7, V_THCCGC_YN);
				cs.setString(8, V_DOCUM_YN);
				cs.setString(9, V_AMEND_YN);
				cs.setString(10, V_SEAL_YN);
				cs.setString(11, V_AMS_YN);
				cs.setString(12, V_CFS_AIR_YN);
				cs.setString(13, V_SHORING_YN);
				cs.setString(14, V_HAND_YN);
				cs.setString(15, V_STORAGE_YN);
				cs.setString(16, V_SHUTTLE_YN);
				cs.setString(17, V_TRUCK_YN);
				cs.setString(18, V_VGM_YN);
				cs.setString(19, V_AIR_YN);
				cs.setString(20, V_FUMIGATION_YN);
				cs.setString(21, V_DESTTRUCK_YN);
				cs.setString(22, V_TRANSMISSION_YN);
				cs.setString(23, V_BL_YN);
				cs.setString(24, V_CUSTOMSC_YN);
				cs.setString(25, V_ISPS_YN);
				cs.setString(26, V_DEST_THC_YN);
				cs.setString(27, V_CLEAN_YN);
				cs.setString(28, V_OTC_YN);
				cs.setString(29, V_WHF_YN);
				cs.setString(30, V_USR_ID);//V_USR_ID
				
				cs.registerOutParameter(31, com.tmax.tibero.TbTypes.CURSOR);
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


