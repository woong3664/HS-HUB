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
<%@page import="org.apache.commons.fileupload.DiskFileUpload"%>
<%@page import="org.apache.commons.fileupload.FileUpload"%>
<%@ page import="java.io.*"%>
<%@ page import="java.text.*"%>
<%@ page import="java.lang.*"%>
<%@ page import="java.util.*"%>
<%@ page import="java.net.*"%>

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
		String V_BP_CD = request.getParameter("V_BP_CD") == null ? "" : request.getParameter("V_BP_CD");
		String V_MAKER = request.getParameter("V_MAKER") == null ? "" : request.getParameter("V_MAKER");
		String V_VALID_TYPE = request.getParameter("V_VALID_TYPE") == null ? "" : request.getParameter("V_VALID_TYPE").toUpperCase();
		String V_DEF_CD = request.getParameter("V_DEF_CD") == null ? "" : request.getParameter("V_DEF_CD").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();
		// 		String V_VALID_DT_FR = request.getParameter("V_VALID_DT_FR") == null ? "" : request.getParameter("V_VALID_DT_FR").toString().substring(0, 10);
		// 		String V_VALID_DT_TO = request.getParameter("V_VALID_DT_TO") == null ? "" : request.getParameter("V_VALID_DT_TO").toString().substring(0, 10);
		// 		String V_VALID_DT_FR2 = request.getParameter("V_VALID_DT_FR2") == null ? "" : request.getParameter("V_VALID_DT_FR2").toString().substring(0, 10);
		// 		String V_VALID_DT_TO2 = request.getParameter("V_VALID_DT_TO2") == null ? "" : request.getParameter("V_VALID_DT_TO2").toString().substring(0, 10);

		if (V_DEF_CD.equals("T")) V_DEF_CD = "";

		if (V_TYPE.equals("S")) {
			cs = conn.prepareCall("call USP_FTA_CERT_INS_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, "");//V_CT_NO			
			cs.setString(4, V_BP_CD);//V_BP_CD			
			cs.setString(5, V_MAKER);//V_MAKER			
			cs.setString(6, "");//V_CERT_CD 			
			cs.setString(7, "");//V_CERT_NO 			
			cs.setString(8, "");//V_ITEM_NO 
			cs.setString(9, V_DEF_CD);//V_DEF_CD 
			cs.setString(10, "");//V_VALID_DT_FR 
			cs.setString(11, "");//V_VALID_DT_TO 
			cs.setString(12, V_VALID_TYPE);//V_VALID_TYPE 
			cs.setString(13, "");//""
			cs.setString(14, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(15, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(15);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("CT_NO", rs.getString("CT_NO"));
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("MAKER", rs.getString("MAKER"));
				subObject.put("CERT_CD", rs.getString("CERT_CD"));
				subObject.put("CERT_NO", rs.getString("CERT_NO"));
				subObject.put("ITEM_NO", rs.getString("ITEM_NO"));
				subObject.put("DEF_CD", rs.getString("DEF_CD"));
				subObject.put("VALID_DT_FR", rs.getString("VALID_DT_FR"));
				subObject.put("VALID_DT_TO", rs.getString("VALID_DT_TO"));
				subObject.put("ADD_FILE", rs.getString("FILE_YN"));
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

			if (jsonData.lastIndexOf("},{") > 0) { //배열일경우
				JSONArray jsonAr = (JSONArray) JSONValue.parse(jsonData);

				for (int i = 0; i < jsonAr.size(); i++) {
					HashMap hashMap = (HashMap) jsonAr.get(i);

					V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString().toUpperCase();
					String V_CT_NO = hashMap.get("CT_NO") == null ? "" : hashMap.get("CT_NO").toString();
					V_BP_CD = hashMap.get("BP_CD") == null ? "" : hashMap.get("BP_CD").toString();
					V_MAKER = hashMap.get("MAKER") == null ? "" : hashMap.get("MAKER").toString();
					String V_CERT_CD = hashMap.get("CERT_CD") == null ? "" : hashMap.get("CERT_CD").toString();
					String V_CERT_NO = hashMap.get("CERT_NO") == null ? "" : hashMap.get("CERT_NO").toString();
					String V_ITEM_NO = hashMap.get("ITEM_NO") == null ? "" : hashMap.get("ITEM_NO").toString();
					V_DEF_CD = hashMap.get("DEF_CD") == null ? "" : hashMap.get("DEF_CD").toString();
					String V_VALID_DT_FR = hashMap.get("VALID_DT_FR") == null || hashMap.get("VALID_DT_FR").equals("null") ? "" : hashMap.get("VALID_DT_FR").toString().substring(0, 10);
					String V_VALID_DT_TO = hashMap.get("VALID_DT_TO") == null || hashMap.get("VALID_DT_TO").equals("null") ? "" : hashMap.get("VALID_DT_TO").toString().substring(0, 10);

					cs = conn.prepareCall("call USP_FTA_CERT_INS_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, V_CT_NO);//V_CT_NO			
					cs.setString(4, V_BP_CD);//V_BP_CD			
					cs.setString(5, V_MAKER);//V_MAKER			
					cs.setString(6, V_CERT_CD);//V_CERT_CD 			
					cs.setString(7, V_CERT_NO);//V_CERT_NO 			
					cs.setString(8, V_ITEM_NO);//V_ITEM_NO 
					cs.setString(9, V_DEF_CD);//V_DEF_CD 
					cs.setString(10, V_VALID_DT_FR);//V_VALID_DT_FR 
					cs.setString(11, V_VALID_DT_TO);//V_VALID_DT_TO 
					cs.setString(12, "");//V_VALID_DT_FR2 
					cs.setString(13, "");//V_VALID_DT_TO2 
					cs.setString(14, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(15, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();

					if (V_TYPE.equals("D")) {
						//로컬용
						//String FilePath = "D:\\TEST\\";
						//서버용
						String FilePath = "/data/FTA_CERT/";

						File FileList = new File(FilePath);

						//해당 폴더의 전체 파일리스트 조회
						String fileList[] = FileList.list();

						//전체파일
						for (int j = 0; j < fileList.length; j++) {
							//파일명 조회
							String FileName = fileList[j];

							//파일명에 eid 값이 존재하는지 체크
							if (FileName.contains(V_CT_NO)) {
								//존재하면 파일삭제
								File deleteFile = new File(FilePath + FileName);
								deleteFile.delete();
							}
						}
					}

				}
			} else {
				JSONObject jsondata = JSONObject.fromObject(jsonData);

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString().toUpperCase();
				String V_CT_NO = jsondata.get("CT_NO") == null ? "" : jsondata.get("CT_NO").toString();
				V_BP_CD = jsondata.get("BP_CD") == null ? "" : jsondata.get("BP_CD").toString();
				V_MAKER = jsondata.get("MAKER") == null ? "" : jsondata.get("MAKER").toString();
				String V_CERT_CD = jsondata.get("CERT_CD") == null ? "" : jsondata.get("CERT_CD").toString();
				String V_CERT_NO = jsondata.get("CERT_NO") == null ? "" : jsondata.get("CERT_NO").toString();
				String V_ITEM_NO = jsondata.get("ITEM_NO") == null ? "" : jsondata.get("ITEM_NO").toString();
				V_DEF_CD = jsondata.get("DEF_CD") == null ? "" : jsondata.get("DEF_CD").toString();
				String V_VALID_DT_FR = jsondata.get("VALID_DT_FR") == null || jsondata.get("VALID_DT_FR").equals("null") ? "" : jsondata.get("VALID_DT_FR").toString().substring(0, 10);
				String V_VALID_DT_TO = jsondata.get("VALID_DT_TO") == null || jsondata.get("VALID_DT_TO").equals("null") ? "" : jsondata.get("VALID_DT_TO").toString().substring(0, 10);

				cs = conn.prepareCall("call USP_FTA_CERT_INS_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, V_CT_NO);//V_CT_NO			
				cs.setString(4, V_BP_CD);//V_BP_CD			
				cs.setString(5, V_MAKER);//V_MAKER			
				cs.setString(6, V_CERT_CD);//V_CERT_CD 			
				cs.setString(7, V_CERT_NO);//V_CERT_NO 			
				cs.setString(8, V_ITEM_NO);//V_ITEM_NO 
				cs.setString(9, V_DEF_CD);//V_DEF_CD 
				cs.setString(10, V_VALID_DT_FR);//V_VALID_DT_FR 
				cs.setString(11, V_VALID_DT_TO);//V_VALID_DT_TO 
				cs.setString(12, "");//V_VALID_DT_FR2 
				cs.setString(13, "");//V_VALID_DT_TO2 
				cs.setString(14, V_USR_ID);//V_USR_ID
				cs.registerOutParameter(15, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();

				if (V_TYPE.equals("D")) {
					//로컬용
					//String FilePath = "D:\\TEST\\";
					//서버용
					String FilePath = "/data/FTA_CERT/";
					File FileList = new File(FilePath);

					//해당 폴더의 전체 파일리스트 조회
					String fileList[] = FileList.list();

					//전체파일
					for (int i = 0; i < fileList.length; i++) {
						//파일명 조회
						String FileName = fileList[i];

						//파일명에 eid 값이 존재하는지 체크
						if (FileName.contains(V_CT_NO)) {
							//존재하면 파일삭제
							File deleteFile = new File(FilePath + FileName);
							deleteFile.delete();
						}
					}
				}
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


