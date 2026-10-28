<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@page import="org.apache.commons.lang.StringUtils"%>
<%@page import="java.io.File"%>
<%@page import="org.apache.commons.fileupload.FileItem"%>
<%@page import="java.util.Iterator"%>
<%@page import="java.util.List"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.util.Date"%>
<%@page import="java.io.PrintWriter"%>
<%@page import="java.io.StringWriter"%>
<%@page import="org.json.simple.JSONArray"%>
<%@page import="org.json.simple.JSONValue"%>
<%@page import="net.sf.json.JSONObject"%>
<%@page import="org.apache.commons.fileupload.DiskFileUpload"%>
<%@page import="org.apache.commons.fileupload.FileUpload"%>
<%@ page import="java.io.*"%>
<%@ page import="java.text.*"%>
<%@ page import="java.lang.*"%>
<%@ page import="java.util.*"%>
<%@ page import="java.net.*"%>
<%@include file="/HSPF01/common/DB_Connection.jsp"%>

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
		String V_MVMT_DT_FR = request.getParameter("V_MVMT_DT_FR") == null ? "" : request.getParameter("V_MVMT_DT_FR").toUpperCase().substring(0, 10);
		String V_MVMT_DT_TO = request.getParameter("V_MVMT_DT_TO") == null ? "" : request.getParameter("V_MVMT_DT_TO").toUpperCase().substring(0, 10);
		String V_M_BP_CD = request.getParameter("V_M_BP_CD") == null ? "" : request.getParameter("V_M_BP_CD").toUpperCase();
		String V_M_BP_NM = request.getParameter("V_M_BP_NM") == null ? "" : request.getParameter("V_M_BP_NM");
		String V_ITEM_CD = request.getParameter("V_ITEM_CD") == null ? "" : request.getParameter("V_ITEM_CD").toUpperCase();
		String V_ITEM_NM = request.getParameter("V_ITEM_NM") == null ? "" : request.getParameter("V_ITEM_NM").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();
		String V_PO_USR_NM = request.getParameter("V_PO_USR_NM") == null ? "" : request.getParameter("V_PO_USR_NM").toUpperCase();
		String V_FILE_IN_SYSTEM_NM = request.getParameter("V_FILE_IN_SYSTEM_NM") == null ? "" : request.getParameter("V_FILE_IN_SYSTEM_NM");
		String V_FILE_NAME = request.getParameter("V_FILE_NAME") == null ? "" : request.getParameter("V_FILE_NAME");

		if (V_TYPE.equals("S")) {
			cs = conn.prepareCall("call USP_003_M_GR_EX_CHG_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID 		
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_MVMT_DT_FR);//V_MVMT_DT_FR
			cs.setString(4, V_MVMT_DT_TO);//V_MVMT_DT_TO 
			cs.setString(5, V_M_BP_CD);//V_M_BP_NM 
			cs.setString(6, V_M_BP_NM);//V_M_BP_NM
			cs.setString(7, "");//V_USR_ID 
			cs.registerOutParameter(8, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(9, "");//V_MVMT_DT 
			cs.setString(10, "");//V_PO_USR_ID 
			cs.setString(11, "");//V_REMARK
			cs.setString(12, V_ITEM_CD);//V_ITEM_CD 
			cs.setString(13, V_ITEM_NM);//V_ITEM_NM
			cs.setString(14, V_PO_USR_NM);//V_PO_USR_NM
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(8);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("MVMT_DT", rs.getString("MVMT_DT"));
				subObject.put("IN_YYYYMM", rs.getString("IN_YYYYMM"));
				//subObject.put("MVMT_NO", rs.getString("MVMT_NO"));
				//subObject.put("IV_TYPE", rs.getString("IV_TYPE"));
				//subObject.put("CUR", rs.getString("CUR"));
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("BP_NM", rs.getString("BP_NM"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				//subObject.put("UNIT", rs.getString("UNIT"));
				subObject.put("GR_QTY", rs.getString("GR_QTY"));
				subObject.put("DN_QTY", rs.getString("DN_QTY"));
				subObject.put("GR_TOT_QTY", rs.getString("GR_TOT_QTY"));
				subObject.put("DN_TOT_QTY", rs.getString("DN_TOT_QTY"));
				//subObject.put("N_IV_QTY", rs.getString("N_IV_QTY"));
				//subObject.put("IV_PRC", rs.getString("IV_PRC"));
				subObject.put("PO_USR_NM", rs.getString("PO_USR_NM"));
				//subObject.put("GR_USR_NM", rs.getString("GR_USR_NM"));
				//subObject.put("PO_REMARK", rs.getString("PO_REMARK"));
				//subObject.put("REMARK", rs.getString("REMARK"));
				//subObject.put("DN_DT", rs.getString("DN_DT"));
				//subObject.put("DN_NO", rs.getString("DN_NO"));
				//subObject.put("DN_SEQ", rs.getString("DN_SEQ"));
				//subObject.put("INVOICE_NO", rs.getString("INVOICE_NO"));
				//subObject.put("INV_NO", rs.getString("INV_NO"));
				subObject.put("QTY_EQ_YN", rs.getString("QTY_EQ_YN"));
				subObject.put("TOT_QTY_EQ_YN", rs.getString("TOT_QTY_EQ_YN"));
				subObject.put("ED_DOC_NO", rs.getString("ED_DOC_NO"));
				subObject.put("FILE_NAME", rs.getString("FILE_NAME"));
				subObject.put("FILE_IN_SYSTEM_NM", rs.getString("FILE_IN_SYSTEM_NM"));
				subObject.put("REMARK", rs.getString("REMARK"));
				subObject.put("PO_USR_ID", rs.getString("PO_USR_ID"));
				subObject.put("DN_DT", rs.getString("DN_DT"));
				subObject.put("DN_PRC", rs.getString("DN_PRC"));
				subObject.put("DN_AMT", rs.getString("DN_AMT"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("D")) {

			//로컬
			//String savePath = "D:\\TEST\\";

			//서버
			String savePath = "/data/S_BL_DOC/";

			// 서버에 실제 저장된 파일명
			String filename = V_FILE_IN_SYSTEM_NM;

			// 실제 내보낼 파일명
			String orgfilename = V_FILE_NAME;

			InputStream in = null;
			OutputStream os = null;
			File file = null;
			boolean skip = false;
			String client = "";
	
			try {

				// 파일을 읽어 스트림에 담기
				try {
					file = new File(savePath, filename);
					in = new FileInputStream(file);
				} catch (FileNotFoundException fe) {
					skip = true;
				}

				client = request.getHeader("User-Agent");

				// 파일 다운로드 헤더 지정
				response.reset();
				response.setContentType("application/octet-stream");
				response.setHeader("Content-Description", "JSP Generated Data");

				if (!skip) {

					// IE
					if (client.indexOf("MSIE") != -1) {
						response.setHeader("Content-Disposition", "attachment; filename=" + new String(orgfilename.getBytes("KSC5601"), "ISO8859_1"));

					} else {
						// 한글 파일명 처리
						orgfilename = new String(orgfilename.getBytes("utf-8"), "iso-8859-1");

						response.setHeader("Content-Disposition", "attachment; filename=\"" + orgfilename + "\"");
						response.setHeader("Content-Type", "application/octet-stream; charset=utf-8");
					}

					response.setHeader("Content-Length", "" + file.length());

					out.clear();
					out = pageContext.pushBody();

					os = response.getOutputStream();
					byte b[] = new byte[(int) file.length()];
					int leng = 0;

					while ((leng = in.read(b)) > 0) {
						os.write(b, 0, leng);
					}
				}
				in.close();
				os.close();
			} finally {
				if (stmt != null) try {
					stmt.close();
				} catch (SQLException ex) {}
				if (conn != null) try {
					conn.close();
				} catch (SQLException ex) {}
			}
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

					V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString();
					String V_MVMT_DT = hashMap.get("MVMT_DT") == null ? "" : hashMap.get("MVMT_DT").toString().substring(0, 10);
					V_M_BP_CD = hashMap.get("BP_CD") == null ? "" : hashMap.get("BP_CD").toString();
					V_ITEM_CD = hashMap.get("ITEM_CD") == null ? "" : hashMap.get("ITEM_CD").toString();
					String V_PO_USR_ID = hashMap.get("PO_USR_ID") == null ? "" : hashMap.get("PO_USR_ID").toString();
					String V_REMARK = hashMap.get("REMARK") == null ? "" : hashMap.get("REMARK").toString();

					cs = conn.prepareCall("call USP_003_M_GR_EX_CHG_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID 		
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, "");//V_MVMT_DT_FR
					cs.setString(4, "");//V_MVMT_DT_TO 
					cs.setString(5, V_M_BP_CD);//V_M_BP_CD 
					cs.setString(6, "");//V_M_BP_NM
					cs.setString(7, V_USR_ID);//V_USR_ID 
					cs.registerOutParameter(8, com.tmax.tibero.TbTypes.CURSOR);
					cs.setString(9, V_MVMT_DT);//V_MVMT_DT 
					cs.setString(10, V_PO_USR_ID);//V_PO_USR_ID 
					cs.setString(11, V_REMARK);//V_REMARK 
					cs.setString(12, V_ITEM_CD);//V_ITEM_CD 
					cs.setString(13, "");//V_ITEM_NM
					cs.setString(14, V_REMARK);//V_REMARK
					cs.executeQuery();

				}
			} else {

				JSONObject jsondata = JSONObject.fromObject(jsonData);

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				String V_MVMT_DT = jsondata.get("MVMT_DT") == null ? "" : jsondata.get("MVMT_DT").toString().substring(0, 10);
				V_M_BP_CD = jsondata.get("BP_CD") == null ? "" : jsondata.get("BP_CD").toString();
				V_ITEM_CD = jsondata.get("ITEM_CD") == null ? "" : jsondata.get("ITEM_CD").toString();
				String V_PO_USR_ID = jsondata.get("PO_USR_ID") == null ? "" : jsondata.get("PO_USR_ID").toString();
				String V_REMARK = jsondata.get("REMARK") == null ? "" : jsondata.get("REMARK").toString();

				cs = conn.prepareCall("call USP_003_M_GR_EX_CHG_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID 		
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, "");//V_MVMT_DT_FR
				cs.setString(4, "");//V_MVMT_DT_TO 
				cs.setString(5, V_M_BP_CD);//V_M_BP_CD 
				cs.setString(6, "");//V_M_BP_NM
				cs.setString(7, V_USR_ID);//V_USR_ID 
				cs.registerOutParameter(8, com.tmax.tibero.TbTypes.CURSOR);
				cs.setString(9, V_MVMT_DT);//V_MVMT_DT 
				cs.setString(10, V_PO_USR_ID);//V_PO_USR_ID 
				cs.setString(11, V_REMARK);//V_REMARK 
				cs.setString(12, V_ITEM_CD);//V_ITEM_CD 
				cs.setString(13, "");//V_ITEM_NM
				cs.setString(14, V_REMARK);//V_REMARK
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


