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
<%@page import="java.io.*"%>
<%@page import="java.text.*"%>
<%@page import="java.lang.*"%>
<%@page import="java.util.*"%>
<%@page import="java.net.*"%>
<%@include file="/HSPF01/common/DB_Connection.jsp"%>
<%@include file="/HSPF01/common/DB_Connection_ERP_TEMP.jsp"%>

<%@page import="org.apache.commons.fileupload.servlet.ServletFileUpload"%>
<%@page	import="org.apache.commons.fileupload.servlet.ServletRequestContext"%>
<%@page import="org.apache.commons.fileupload.disk.DiskFileItemFactory"%>
<%@page import="java.io.IOException"%>
<%@page import="java.nio.file.Files"%>
<%@page import="java.nio.file.StandardCopyOption"%>
<%@page import="org.zeroturnaround.zip.ZipUtil"%>
<%@page import="org.zeroturnaround.zip.commons.IOUtils"%>
<%@page import="java.nio.file.Path"%>
<%@page import="java.nio.file.Paths"%>

<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%

	ResultSet rs = null;
	CallableStatement cs = null;
	JSONObject jsonObject = new JSONObject();
	JSONArray jsonArray = new JSONArray();
	JSONObject subObject = null;
	try {
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE");
		String V_REC_NO = request.getParameter("V_REC_NO") == null ? "" : request.getParameter("V_REC_NO");
		String V_REC_SEQ = request.getParameter("V_REC_SEQ") == null ? "" : request.getParameter("V_REC_SEQ");
		String V_DUE_DT = request.getParameter("V_DUE_DT") == null ? "" : request.getParameter("V_DUE_DT");
		String V_MONEY_YN = request.getParameter("V_MONEY_YN") == null ? "" : request.getParameter("V_MONEY_YN");
		String V_ITEM_NM = request.getParameter("V_ITEM_NM") == null ? "" : request.getParameter("V_ITEM_NM");
		String V_DI = request.getParameter("V_DI") == null ? "" : request.getParameter("V_DI");
		
		String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "" : request.getParameter("V_COMP_ID");
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID");
		String V_FILE_NM = request.getParameter("V_FILE_NM") == null ? "" : request.getParameter("V_FILE_NM");
		String V_D_TYPE = request.getParameter("V_D_TYPE") == null ? "" : request.getParameter("V_D_TYPE");
		String V_FILE_IN_SYSTEM_NM = request.getParameter("V_FILE_IN_SYSTEM_NM") == null ? "" : request.getParameter("V_FILE_IN_SYSTEM_NM");
		
		/* 파일업로드 */
		if (V_TYPE.equals("I") || V_TYPE.equals("ID")) {
			if (FileUpload.isMultipartContent(request)) {
				DiskFileUpload fileUpload = new DiskFileUpload();
				fileUpload.setRepositoryPath("/");
				fileUpload.setSizeMax(100 * 1024 * 1024);
				fileUpload.setSizeThreshold(1024 * 50);
				List items = fileUpload.parseRequest(request);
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
						V_FILE_IN_SYSTEM_NM = V_REC_NO + '_' + time + ext;

						//로컬용
 						//File file = new File("C:\\data\\V_SAMPLE\\" + V_FILE_IN_SYSTEM_NM);

						//서버용
						File file = new File("/data/V_SAMPLE/" + V_FILE_IN_SYSTEM_NM);
						
						request.setAttribute("file", file);
						item.write(file);
						item.delete();
						cs = conn.prepareCall("call USP_V_ALTMT_SAMPLE_TOT_FILE_HSPF(?,?,?,?,?,?,?,?,?)");
						cs.setString(1, V_COMP_ID);
						cs.setString(2, V_TYPE);
						cs.setString(3, V_REC_NO);
						cs.setString(4, "");
						cs.setString(5, V_FILE_NM);
						cs.setString(6, V_FILE_IN_SYSTEM_NM);
						cs.setString(7, V_USR_ID);
						cs.registerOutParameter(8, com.tmax.tibero.TbTypes.CURSOR);
						cs.setString(9, V_D_TYPE);
						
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
		} else if (V_TYPE.equals("TOT_D")) {
			String[] V_REC_NO_ARR = V_REC_NO.split(",");
			String[] V_DUE_DT_ARR = V_DUE_DT.split(",");
			String[] V_MONEY_YN_ARR = V_MONEY_YN.split(",");
			String[] V_ITEM_NM_ARR = V_ITEM_NM.split(",");
			String[] V_DI_ARR = V_DI.split(",");
			
			long curr = System.currentTimeMillis(); // 또는 System.nanoTime();
			SimpleDateFormat sdf2 = new SimpleDateFormat("yyyyMMdd_HHmmssSSS");
			String time = sdf2.format(new Date(curr));
			
			String path = "/data/V_SAMPLE/SAMPLE_ZIP_" + time; //폴더 경로
			File Folder = new File(path);

			Folder.mkdir();
			for(int i = 0; i < V_REC_NO_ARR.length; i++) {	//날짜 내수 유상 품목명
				String path_sub = "/data/V_SAMPLE/SAMPLE_ZIP_" + time + "/" + V_DUE_DT_ARR[i] +'_'+ V_DI_ARR[i] +'_'+ V_MONEY_YN_ARR[i] +'_'+ V_ITEM_NM_ARR[i]; //폴더 경로
				File Folder_sub = new File(path_sub);
				
				Folder_sub.mkdir();
				
				String sql = "";
				sql += " SELECT FILE_IN_SYSTEM_NM,FILE_NM FROM V_ALTMT_SAMPLE_TOT_FILE_HSPF ";
				sql += " WHERE COMP_ID='" + V_COMP_ID + "' AND REC_NO='" + V_REC_NO_ARR[i] + "'";

				rs = stmt.executeQuery(sql);
				
				
				while (rs.next()) {
					 File file = new File("/data/V_SAMPLE/" + rs.getString("FILE_IN_SYSTEM_NM"));
					 Path Filepath =  Paths.get("/data/V_SAMPLE/SAMPLE_ZIP_" + time + "/" + V_DUE_DT_ARR[i] +'_'+ V_DI_ARR[i] +'_'+ V_MONEY_YN_ARR[i] +'_'+ V_ITEM_NM_ARR[i] + "/" + rs.getString("FILE_NM"));
					 //파일명이랑 확자자명 분리
					 String[] fileName = rs.getString("FILE_NM").split("[.]");
					
							 
					 if(Files.exists(Filepath)){
						 //파일이 존재하면 참을 반환
						 //여기에 번호 추가해서 파일 생성
						 int seq = 1;
						 while(true){
							 Path Filepath_2 =  Paths.get("/data/V_SAMPLE/SAMPLE_ZIP_" + time + "/" + V_DUE_DT_ARR[i] +'_'+ V_DI_ARR[i] +'_'+ V_MONEY_YN_ARR[i] +'_'+ V_ITEM_NM_ARR[i] + "/" + fileName[0]+"("+seq+")"+"."+fileName[1]);
							 if(Files.exists(Filepath_2)){
								 seq++;
								 continue;
							 }
							 else{
								 File newFile = new File("/data/V_SAMPLE/SAMPLE_ZIP_" + time + "/" + V_DUE_DT_ARR[i] +'_'+ V_DI_ARR[i] +'_'+ V_MONEY_YN_ARR[i] +'_'+ V_ITEM_NM_ARR[i] + "/" + fileName[0]+"("+seq+")"+"."+fileName[1]);
								 Files.copy(file.toPath(), newFile.toPath(),  StandardCopyOption.REPLACE_EXISTING); 
								 break;
							 }
					 	 }
					 }
					 else{
						 File newFile = new File("/data/V_SAMPLE/SAMPLE_ZIP_" + time + "/" + V_DUE_DT_ARR[i] +'_'+ V_DI_ARR[i] +'_'+ V_MONEY_YN_ARR[i] +'_'+ V_ITEM_NM_ARR[i] + "/" + rs.getString("FILE_NM"));
						 Files.copy(file.toPath(), newFile.toPath(),  StandardCopyOption.REPLACE_EXISTING); 
					 }
					 
				}
			}
			
			ZipUtil.pack(new File("/data/V_SAMPLE/SAMPLE_ZIP_" + time), new File("/data/V_SAMPLE/SAMPLE_ZIP_" + time + ".zip"));
			
			for(int i = 0; i < V_REC_NO_ARR.length; i++) {
				path = "/data/V_SAMPLE/SAMPLE_ZIP_" + time + "/" + V_DUE_DT_ARR[i] +'_'+ V_DI_ARR[i] +'_'+ V_MONEY_YN_ARR[i] +'_'+ V_ITEM_NM_ARR[i];
				File deleteFolder = new File(path);
				
				if(deleteFolder.exists()){
					File[] deleteFolderList = deleteFolder.listFiles();
					
					for (int j = 0; j < deleteFolderList.length; j++) {
						deleteFolderList[j].delete(); 
					}
					
					//if(deleteFolderList.length == 0 && deleteFolder.isDirectory()){
						deleteFolder.delete();
					//}
				}
			}
			
			path = "/data/V_SAMPLE/SAMPLE_ZIP_" + time;
			File deleteFolder = new File(path);
			deleteFolder.delete();
			
			
			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print("SAMPLE_ZIP_" + time + ".zip");
			pw.flush();
			pw.close();
		} 	
		else if (V_TYPE.equals("D")) {

			//로컬
			//String savePath = "D:\\TEST\\";

			//서버
			String savePath = "/data/V_SAMPLE/";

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
		} else if (V_TYPE.equals("S")|| V_TYPE.equals("SCF")|| V_TYPE.equals("SCE") || V_TYPE.equals("SAF")) {

			cs = conn.prepareCall("call USP_V_ALTMT_SAMPLE_TOT_FILE_HSPF(?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);
			cs.setString(2, V_TYPE);
			cs.setString(3, V_REC_NO);
			cs.setString(4, "");
			cs.setString(5, "");
			cs.setString(6, "");
			cs.setString(7, V_USR_ID);
			cs.registerOutParameter(8, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(9, V_TYPE);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(8);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("REC_NO", rs.getString("REC_NO"));
				subObject.put("REC_SEQ", rs.getString("REC_SEQ"));
				subObject.put("FILE_NM", rs.getString("FILE_NM"));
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
					V_REC_NO = hashMap.get("REC_NO") == null ? "" : hashMap.get("REC_NO").toString();
					V_REC_SEQ = hashMap.get("REC_SEQ") == null ? "" : hashMap.get("REC_SEQ").toString();
					V_FILE_NM = hashMap.get("FILE_NM") == null ? "" : hashMap.get("FILE_NM").toString();
					V_FILE_IN_SYSTEM_NM = hashMap.get("FILE_IN_SYSTEM_NM") == null ? "" : hashMap.get("FILE_IN_SYSTEM_NM").toString();
				
					cs = conn.prepareCall("call USP_V_ALTMT_SAMPLE_TOT_FILE_HSPF(?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);
					cs.setString(2, V_TYPE);
					cs.setString(3, V_REC_NO);
					cs.setString(4, V_REC_SEQ);
					cs.setString(5, V_FILE_NM);
					cs.setString(6, V_FILE_IN_SYSTEM_NM);
					cs.setString(7, V_USR_ID);
					cs.registerOutParameter(8, com.tmax.tibero.TbTypes.CURSOR);
					cs.setString(9, V_D_TYPE);
					cs.executeQuery();
					
					//로컬용
					//File file = new File("C:\\data\\V_SAMPLE\\" + V_FILE_IN_SYSTEM_NM);

					//서버용
					File file = new File("/data/V_SAMPLE/" + V_FILE_IN_SYSTEM_NM);
					
					//파일 삭제
					request.setAttribute("file", file);
					if (!file.isDirectory())
						file.delete();
				}
			} else {
				JSONObject jsondata = JSONObject.fromObject(jsonData);

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				V_REC_NO = jsondata.get("REC_NO") == null ? "" : jsondata.get("REC_NO").toString();
				V_REC_SEQ = jsondata.get("REC_SEQ") == null ? "" : jsondata.get("REC_SEQ").toString();
				V_FILE_NM = jsondata.get("FILE_NM") == null ? "" : jsondata.get("FILE_NM").toString();
				V_FILE_IN_SYSTEM_NM = jsondata.get("FILE_IN_SYSTEM_NM") == null ? "" : jsondata.get("FILE_IN_SYSTEM_NM").toString();
				
				cs = conn.prepareCall("call USP_V_ALTMT_SAMPLE_TOT_FILE_HSPF(?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);
				cs.setString(2, V_TYPE);
				cs.setString(3, V_REC_NO);
				cs.setString(4, V_REC_SEQ);
				cs.setString(5, V_FILE_NM);
				cs.setString(6, V_FILE_IN_SYSTEM_NM);
				cs.setString(7, V_USR_ID);
				cs.registerOutParameter(8, com.tmax.tibero.TbTypes.CURSOR);
				cs.setString(9, V_D_TYPE);
				cs.executeQuery();

				//로컬용
				//File file = new File("C:\\data\\V_SAMPLE" + V_FILE_IN_SYSTEM_NM);

				//서버용
				File file = new File("/data/V_SAMPLE/" + V_FILE_IN_SYSTEM_NM);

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
