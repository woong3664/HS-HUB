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
<%-- <%@page import="org.apache.commons.fileupload.DiskFileUpload"%> --%>
<%-- <%@page import="org.apache.commons.fileupload.FileUpload"%> --%>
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
		String V_BP_CD = request.getParameter("V_BP_CD") == null ? "" : request.getParameter("V_BP_CD");
		String V_ITEM_CD = request.getParameter("V_ITEM_CD") == null ? "" : request.getParameter("V_ITEM_CD");
		String V_ITEM_NM = request.getParameter("V_ITEM_NM") == null ? "" : request.getParameter("V_ITEM_NM");
		String V_TYPE_CD = request.getParameter("V_TYPE_CD") == null ? "" : request.getParameter("V_TYPE_CD");
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID");
		String V_FILE_NAME = request.getParameter("V_FILE_NAME") == null ? "" : request.getParameter("V_FILE_NAME");
		String V_FILE_IN_SYSTEM_NM = request.getParameter("V_FILE_IN_SYSTEM_NM") == null ? "" : request.getParameter("V_FILE_IN_SYSTEM_NM");
		
		/* 파일업로드 */
		if (V_TYPE.equals("I")) {
			if (ServletFileUpload.isMultipartContent(request)) {
// 				DiskFileUpload fileUpload = new DiskFileUpload();
// 				fileUpload.setRepositoryPath("/");
// 				fileUpload.setSizeMax(100 * 1024 * 1024);
// 				fileUpload.setSizeThreshold(1024 * 50);
// 				List items = fileUpload.parseRequest(request);
// 				Iterator iterator = items.iterator();

				DiskFileItemFactory diskFactory = new DiskFileItemFactory();
				diskFactory.setSizeThreshold(1024 * 50);
				diskFactory.setRepository(new File(System.getProperty("java.io.tmpdir")));
				ServletFileUpload uploadHandler = new ServletFileUpload(diskFactory);
				List<FileItem> items = uploadHandler.parseRequest(request); 
				Iterator iterator = items.iterator();

				V_FILE_NAME = "";
				V_FILE_IN_SYSTEM_NM = "";

				while (iterator.hasNext()) {
					FileItem item = (FileItem) iterator.next();
					if (!item.isFormField() && item.getSize() > 0) {

						int pos = item.getName().lastIndexOf(".");
						String ext = item.getName().substring(pos);

						long curr = System.currentTimeMillis(); // 또는 System.nanoTime();
						SimpleDateFormat sdf2 = new SimpleDateFormat("yyyyMMdd_HHmmssSSS");
						String time = sdf2.format(new Date(curr));
						V_FILE_NAME = item.getName();
// 						V_FILE_IN_SYSTEM_NM = V_BP_CD + '_' + V_ITEM_CD + '_' + time + ext;
						
						String V_TYPE_NM = V_TYPE_CD;
						if(V_TYPE_CD.equals("SPEC")){
							V_TYPE_NM = "COC";
						}
						
						String[] findList = { "/", "\"", "*", ":" };
						String[] replList = { "_", "'", "x", ";" };
						V_ITEM_NM = StringUtils.replaceEach(V_ITEM_NM, findList, replList);
						V_FILE_IN_SYSTEM_NM = V_ITEM_CD + "_" + V_ITEM_NM + "_" + V_TYPE_NM + "_" + time + ext;

						//로컬용
 						//File file = new File("D:\\TEST\\" + V_FILE_IN_SYSTEM_NM);

						//서버용
						File file = new File("/data/MSDS/" + V_FILE_IN_SYSTEM_NM);
						
						request.setAttribute("file", file);
						item.write(file);
						item.delete();
						
						cs = conn.prepareCall("call USP_003_MSDS_FILE_INS_TOT_HSPF(?,?,?,?,?,?,?,?,?,?)");
						cs.setString(1, V_COMP_ID);
						cs.setString(2, V_TYPE);
						cs.setString(3, V_BP_CD); // V_BP_CD
						cs.setString(4, V_ITEM_CD); // V_ITEM_CD
						cs.setString(5, V_TYPE_CD); // V_TYPE_CD
						cs.setString(6, ""); // V_SEQ
// 						cs.setString(7, V_FILE_NAME);
						cs.setString(7, V_FILE_IN_SYSTEM_NM);
						cs.setString(8, V_FILE_IN_SYSTEM_NM);
						cs.setString(9, V_USR_ID);
						cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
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
		} else if (V_TYPE.equals("D")) {

			//로컬
			//String savePath = "D:\\TEST\\";

			//서버
			String savePath = "/data/MSDS/";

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

			/*파일목록조회*/
		} else if (V_TYPE.equals("S")) {

			cs = conn.prepareCall("call USP_003_MSDS_FILE_INS_TOT_HSPF(?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID); // V_COMP_ID
			cs.setString(2, V_TYPE); // V_TYPE
			cs.setString(3, V_BP_CD); // V_BP_CD
			cs.setString(4, V_ITEM_CD); // V_ITEM_CD
			cs.setString(5, V_TYPE_CD); // V_TYPE_CD
			cs.setString(6, ""); // V_SEQ
			cs.setString(7, ""); // V_FILE_NAME
			cs.setString(8, ""); // V_FILE_IN_SYSTEM_NM
			cs.setString(9, V_USR_ID); // V_USR_ID
			cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(10);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("TYPE_CD", rs.getString("TYPE_CD"));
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
					V_BP_CD = hashMap.get("BP_CD") == null ? "" : hashMap.get("BP_CD").toString();
					V_ITEM_CD = hashMap.get("ITEM_CD") == null ? "" : hashMap.get("ITEM_CD").toString();
					V_TYPE_CD = hashMap.get("TYPE_CD") == null ? "" : hashMap.get("TYPE_CD").toString();
					String V_SEQ = hashMap.get("SEQ") == null ? "" : hashMap.get("SEQ").toString();
					V_FILE_NAME = hashMap.get("FILE_NAME") == null ? "" : hashMap.get("FILE_NAME").toString();
					V_FILE_IN_SYSTEM_NM = hashMap.get("FILE_IN_SYSTEM_NM") == null ? "" : hashMap.get("FILE_IN_SYSTEM_NM").toString();
				
					cs = conn.prepareCall("call USP_003_MSDS_FILE_INS_TOT_HSPF(?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID); // V_COMP_ID
					cs.setString(2, V_TYPE); // V_TYPE
					cs.setString(3, V_BP_CD); // V_BP_CD
					cs.setString(4, V_ITEM_CD); // V_ITEM_CD
					cs.setString(5, V_TYPE_CD); // V_TYPE_CD
					cs.setString(6, V_SEQ); // V_SEQ
					cs.setString(7, V_FILE_NAME); // V_FILE_NAME
					cs.setString(8, V_FILE_IN_SYSTEM_NM); // V_FILE_IN_SYSTEM_NM
					cs.setString(9, V_USR_ID); // V_USR_ID
					cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();
					
					//로컬용
					//File file = new File("D:\\TEST\\" + V_FILE_IN_SYSTEM_NM);

					//서버용
					File file = new File("/data/MSDS/" + V_FILE_IN_SYSTEM_NM);
					
					//파일 삭제
					request.setAttribute("file", file);
					if (!file.isDirectory())
						file.delete();
				}
			} else {
				JSONObject jsondata = JSONObject.fromObject(jsonData);

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				V_BP_CD = jsondata.get("BP_CD") == null ? "" : jsondata.get("BP_CD").toString();
				V_ITEM_CD = jsondata.get("ITEM_CD") == null ? "" : jsondata.get("ITEM_CD").toString();
				V_TYPE_CD = jsondata.get("TYPE_CD") == null ? "" : jsondata.get("TYPE_CD").toString();
				String V_SEQ = jsondata.get("SEQ") == null ? "" : jsondata.get("SEQ").toString();
				V_FILE_NAME = jsondata.get("FILE_NAME") == null ? "" : jsondata.get("FILE_NAME").toString();
				V_FILE_IN_SYSTEM_NM = jsondata.get("FILE_IN_SYSTEM_NM") == null ? "" : jsondata.get("FILE_IN_SYSTEM_NM").toString();
				
				cs = conn.prepareCall("call USP_003_MSDS_FILE_INS_TOT_HSPF(?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID); // V_COMP_ID
				cs.setString(2, V_TYPE); // V_TYPE
				cs.setString(3, V_BP_CD); // V_BP_CD
				cs.setString(4, V_ITEM_CD); // V_ITEM_CD
				cs.setString(5, V_TYPE_CD); // V_TYPE_CD
				cs.setString(6, V_SEQ); // V_SEQ
				cs.setString(7, V_FILE_NAME); // V_FILE_NAME
				cs.setString(8, V_FILE_IN_SYSTEM_NM); // V_FILE_IN_SYSTEM_NM
				cs.setString(9, V_USR_ID); // V_USR_ID
				cs.registerOutParameter(10, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();
				
				//로컬용
				//File file = new File("D:\\TEST\\" + V_FILE_IN_SYSTEM_NM);

				//서버용
				File file = new File("/data/MSDS/" + V_FILE_IN_SYSTEM_NM);
				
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
	}
%>
