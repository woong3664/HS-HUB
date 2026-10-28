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
<%@page import="org.apache.commons.fileupload.servlet.ServletFileUpload"%>
<%@page import="org.apache.commons.fileupload.servlet.ServletRequestContext"%>
<%@page import="org.apache.commons.fileupload.disk.DiskFileItemFactory"%>
<%@ page import="java.io.*"%>
<%@ page import="java.text.*"%>
<%@ page import="java.lang.*"%>
<%@ page import="java.util.*"%>
<%@ page import="java.net.*"%>
<%@include file="/HSPF01/common/DB_Connection.jsp"%>
<%@ include file="/HSPF01/common/DB_Connection_ERP_TEMP.jsp"%>


<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%
	ResultSet rs = null;
	CallableStatement cs = null;
	JSONObject jsonObject = new JSONObject();
	JSONArray jsonArray = new JSONArray();
	JSONObject subObject = null;
	try {
		String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "" : request.getParameter("V_COMP_ID");
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE");
		String V_LC_REQ_NO = request.getParameter("V_LC_REQ_NO") == null ? "" : request.getParameter("V_LC_REQ_NO");
		String V_SEQ = request.getParameter("V_SEQ") == null ? "" : request.getParameter("V_SEQ");
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID");
		String V_FILE_NM = request.getParameter("V_FILE_NM") == null ? "" : request.getParameter("V_FILE_NM");
		String V_FILE_IN_SYSTEM_NM = request.getParameter("V_FILE_IN_SYSTEM_NM") == null ? "" : request.getParameter("V_FILE_IN_SYSTEM_NM");
		
		/* 파일업로드 */
		if (V_TYPE.equals("I")) {
			if (ServletFileUpload.isMultipartContent(request)) {

				DiskFileItemFactory diskFactory = new DiskFileItemFactory();
				diskFactory.setSizeThreshold(1024 * 50);
				diskFactory.setRepository(new File(System.getProperty("java.io.tmpdir")));
				ServletFileUpload uploadHandler = new ServletFileUpload(diskFactory);
				List<FileItem> items = uploadHandler.parseRequest(request); 
				Iterator iterator = items.iterator();

				V_FILE_NM = "";
				V_FILE_IN_SYSTEM_NM = "";

				while (iterator.hasNext()) {
					FileItem item = (FileItem) iterator.next();
					if (!item.isFormField() && item.getSize() > 0) {

						int pos = item.getName().lastIndexOf(".");
						String ext = item.getName().substring(pos);

						long curr = System.currentTimeMillis(); // 또는 System.nanoTime();
						SimpleDateFormat sdf2 = new SimpleDateFormat("yyyyMMdd_HHmmssSSS");
						String time = sdf2.format(new Date(curr));
						V_FILE_NM = item.getName();
						V_FILE_IN_SYSTEM_NM = V_LC_REQ_NO + "_LC_" + time + ext;

						//로컬용
						//File file = new File("C:\\TEST\\" + V_FILE_IN_SYSTEM_NM);

						//서버용
						File file = new File("/data/LC_TEST/" + V_FILE_IN_SYSTEM_NM);
						
						request.setAttribute("file", file);
						item.write(file);
						item.delete();
						
						cs = conn.prepareCall("call USP_003_G_M_LC_IN_TOT_HSPF_FILE(?,?,?,?,?,?,?,?,?)");
						cs.setString(1, V_COMP_ID);
						cs.setString(2, V_TYPE);
						cs.setString(3, V_LC_REQ_NO); 
						cs.setString(4, "LC"); 
						cs.setString(5, "1");
 						cs.setString(6, V_FILE_NM);
						cs.setString(7, V_FILE_IN_SYSTEM_NM);
						cs.setString(8, V_USR_ID);
						cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
						cs.executeQuery();

						jsonObject.put("success", true);
						PrintWriter pw = response.getWriter();
						pw.print(jsonObject);
						pw.flush();
						pw.close();

					}
				}
			}
			response.setContentType("text/html");

			/* 파일다운로드 */
		} else if (V_TYPE.equals("SS")) {
			String sql = "";
			sql += " SELECT A.LC_REQ_NO, A.FILE_IN_SYSTEM_NM, C.LC_DOC_NO, A.DOC_TYPE, A.DOC_SEQ  ";
			sql += " FROM M_LC_AGENT_FILE A ";
			sql += " LEFT OUTER JOIN M_LC_AGENT_CFM_TOT_HSPF B ";
			sql += " 	ON A.COMP_ID = B.COMP_ID ";
			sql += " 	AND A.LC_REQ_NO = B.LC_REQ_NO ";
			sql += " LEFT OUTER JOIN M_LC_HDR_TOT_HSPF C ";
			sql += " 	ON B.COMP_ID = C.COMP_ID ";
			sql += " 	AND B.LC_NO = C.LC_NO ";
			sql += " WHERE B.CFM_YN = 'Y' ";
			sql += " AND A.LC_REQ_NO IN ( "+ V_LC_REQ_NO +" ) ;";

			rs = stmt.executeQuery(sql);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("LC_REQ_NO", rs.getString("LC_REQ_NO"));
				subObject.put("FILE_IN_SYSTEM_NM", rs.getString("FILE_IN_SYSTEM_NM"));
				subObject.put("LC_DOC_NO", rs.getString("LC_DOC_NO"));
				subObject.put("DOC_TYPE", rs.getString("DOC_TYPE"));
				subObject.put("DOC_SEQ", rs.getString("DOC_SEQ"));
				jsonArray.add(subObject);
			}
			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();
		} else if (V_TYPE.equals("DD")) {
			
			String V_LC_DOC_NO = request.getParameter("V_LC_DOC_NO") == null ? "" : request.getParameter("V_LC_DOC_NO");
			String V_DOC_TYPE = request.getParameter("V_DOC_TYPE") == null ? "" : request.getParameter("V_DOC_TYPE");
			String V_DOC_SEQ = request.getParameter("V_DOC_SEQ") == null ? "" : request.getParameter("V_DOC_SEQ");

			//로컬
			//String savePath = "C:\\TEST\\";

			//서버
			String savePath = "/data/LC_TEST/";

			// 서버에 실제 저장된 파일명
			String filename = V_FILE_IN_SYSTEM_NM;

			
			int pos = V_FILE_IN_SYSTEM_NM.lastIndexOf(".");
			String ext = V_FILE_IN_SYSTEM_NM.substring(pos);

			// 실제 내보낼 파일명
			String orgfilename = V_LC_DOC_NO +"_"+ V_DOC_TYPE +"_"+ V_DOC_SEQ + ext;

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

			/*파일목록조회*/
		} else if (V_TYPE.equals("D")) {

			//로컬
			//String savePath = "C:\\TEST\\";

			//서버
			String savePath = "/data/LC_TEST/";

			// 서버에 실제 저장된 파일명
			String filename = V_FILE_IN_SYSTEM_NM;

			// 실제 내보낼 파일명
			String orgfilename = V_FILE_NM;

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

			/*파일목록조회*/
		} else if (V_TYPE.equals("S")) {

			cs = conn.prepareCall("call USP_003_G_M_LC_IN_TOT_HSPF_FILE(?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID); // V_COMP_ID
			cs.setString(2, V_TYPE); // V_TYPE
			cs.setString(3, V_LC_REQ_NO); // V_LC_REQ_NO
			cs.setString(4, "LC"); 
			cs.setString(5, ""); // V_SEQ
			cs.setString(6, ""); // V_FILE_NM
			cs.setString(7, ""); // V_FILE_IN_SYSTEM_NM
			cs.setString(8, V_USR_ID); // V_USR_ID
			cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(9);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("LC_REQ_NO", rs.getString("LC_REQ_NO"));
				subObject.put("SEQ", rs.getString("SEQ"));
				subObject.put("FILE_NAME", rs.getString("FILE_NAME"));
				subObject.put("FILE_IN_SYSTEM_NM", rs.getString("FILE_IN_SYSTEM_NM"));
				subObject.put("INSRT_DT", rs.getString("INSRT_DT"));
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
		/*파일삭제*/
		else if (V_TYPE.equals("SYNC")) {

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
					V_LC_REQ_NO = hashMap.get("LC_REQ_NO") == null ? "" : hashMap.get("LC_REQ_NO").toString();
					V_SEQ = hashMap.get("SEQ") == null ? "" : hashMap.get("SEQ").toString();
					V_FILE_NM = hashMap.get("FILE_NAME") == null ? "" : hashMap.get("FILE_NAME").toString();
					V_FILE_IN_SYSTEM_NM = hashMap.get("FILE_IN_SYSTEM_NM") == null ? "" : hashMap.get("FILE_IN_SYSTEM_NM").toString();
				
					cs = conn.prepareCall("call USP_003_G_M_LC_IN_TOT_HSPF_FILE(?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID); // V_COMP_ID
					cs.setString(2, V_TYPE); // V_TYPE
					cs.setString(3, V_LC_REQ_NO); // V_LC_REQ_NO
					cs.setString(4, "LC"); 
					cs.setString(5, V_SEQ); // V_SEQ
					cs.setString(6, V_FILE_NM); // V_FILE_NM
					cs.setString(7, V_FILE_IN_SYSTEM_NM); // V_FILE_IN_SYSTEM_NM
					cs.setString(8, V_USR_ID); // V_USR_ID
					cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();

					//로컬용
					//File file = new File("C:\\TEST\\" + V_FILE_IN_SYSTEM_NM);

					//서버용
					File file = new File("/data/LC_TEST/" + V_FILE_IN_SYSTEM_NM);
					
					//파일 삭제
					request.setAttribute("file", file);
					if (!file.isDirectory())
						file.delete();
				}
			} else {
				JSONObject jsondata = JSONObject.fromObject(jsonData);
	
				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				V_LC_REQ_NO = jsondata.get("LC_REQ_NO") == null ? "" : jsondata.get("LC_REQ_NO").toString();
				V_SEQ = jsondata.get("SEQ") == null ? "" : jsondata.get("SEQ").toString();
				V_FILE_NM = jsondata.get("FILE_NAME") == null ? "" : jsondata.get("FILE_NAME").toString();
				V_FILE_IN_SYSTEM_NM = jsondata.get("FILE_IN_SYSTEM_NM") == null ? "" : jsondata.get("FILE_IN_SYSTEM_NM").toString();
				
				cs = conn.prepareCall("call USP_003_G_M_LC_IN_TOT_HSPF_FILE(?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID); // V_COMP_ID
				cs.setString(2, V_TYPE); // V_TYPE
				cs.setString(3, V_LC_REQ_NO); // V_LC_REQ_NO
				cs.setString(4, "LC"); 
				cs.setString(5, V_SEQ); // V_SEQ
				cs.setString(6, V_FILE_NM); // V_FILE_NM
				cs.setString(7, V_FILE_IN_SYSTEM_NM); // V_FILE_IN_SYSTEM_NM
				cs.setString(8, V_USR_ID); // V_USR_ID
				cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();

				//로컬용
				//File file = new File("C:\\TEST\\" + V_FILE_IN_SYSTEM_NM);

				//서버용
				File file = new File("/data/LC_TEST/" + V_FILE_IN_SYSTEM_NM);
				
				//파일 삭제
				request.setAttribute("file", file);
				if (!file.isDirectory())
					file.delete();
			}
		}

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
		if (e_conn != null) try {
			e_conn.close();
		} catch (SQLException ex) {}
		
		////MSSQL
		//if (e_cs != null) try {
		//	e_cs.close();
		//} catch (SQLException ex) {}
		//if (e_rs != null) try {
		//	e_rs.close();
		//} catch (SQLException ex) {}
		//if (e_stmt != null) try {
		//	e_stmt.close();
		//} catch (SQLException ex) {}
		//if (e_conn != null) try {
		//	e_conn.close();
		//} catch (SQLException ex) {}
	}
%>
