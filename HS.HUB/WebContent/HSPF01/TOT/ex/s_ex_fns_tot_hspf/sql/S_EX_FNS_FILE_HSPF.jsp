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
<%@page import="org.apache.poi.xssf.usermodel.XSSFCell"%>
<%@page import="org.apache.poi.xssf.usermodel.XSSFCellStyle"%>
<%@page import="org.apache.poi.xssf.usermodel.XSSFFont"%>
<%@page import="org.apache.poi.ss.usermodel.VerticalAlignment"%>
<%@page import="org.apache.poi.xssf.usermodel.XSSFRow"%>
<%@page import="org.apache.poi.xssf.usermodel.XSSFSheet"%>
<%@page import="org.apache.poi.xssf.usermodel.XSSFWorkbook"%>
<%@page import="org.apache.poi.xssf.usermodel.XSSFDataFormat"%>
<%@page import="org.apache.poi.ss.util.CellRangeAddress"%>
<%@page import="org.apache.poi.ss.usermodel.DateUtil"%>
<%@page import="org.apache.poi.ss.usermodel.HorizontalAlignment"%>
<%@page import="org.apache.poi.ss.usermodel.Font"%>
<%@page import="org.apache.poi.ss.usermodel.BorderStyle"%>
<%@ page import="java.nio.file.Path"%>
<%@ page import="java.nio.file.Paths"%>
<%@ page import="java.nio.file.Files"%>
<%@ page import="java.nio.file.LinkOption"%>

<%
	ResultSet rs = null;
	CallableStatement cs = null;
	JSONObject jsonObject = new JSONObject();
	JSONArray jsonArray = new JSONArray();
	JSONObject subObject = null;
	try {
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE");
		String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "" : request.getParameter("V_COMP_ID");
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID");
		String V_GLOBIS_YN = request.getParameter("V_GLOBIS_YN") == null ? "" : request.getParameter("V_GLOBIS_YN");
		String V_FILE_NAME2 = request.getParameter("V_FILE_NAME") == null ? "" : request.getParameter("V_FILE_NAME");
		String V_FILE_IN_SYSTEM_NM2 = request.getParameter("V_FILE_IN_SYSTEM_NM") == null ? "" : request.getParameter("V_FILE_IN_SYSTEM_NM");
		//String V_VALID_DT = request.getParameter("V_VALID_DT") == null || request.getParameter("V_VALID_DT").equals("") ? "" : request.getParameter("V_VALID_DT").toString().substring(0, 10);

		/* 파일업로드 */
		if (V_TYPE.equals("I")) {
			if (FileUpload.isMultipartContent(request)) {
				DiskFileUpload fileUpload = new DiskFileUpload();
				//서버용
				fileUpload.setRepositoryPath("/");
				//로컬용
				//fileUpload.setRepositoryPath("D:\\");
				fileUpload.setSizeMax(100 * 1024 * 1024);
				fileUpload.setSizeThreshold(1024 * 50);
				List items = fileUpload.parseRequest(request);
				Iterator iterator = items.iterator();

				String V_FILE_NAME = "";
				String V_FILE_IN_SYSTEM_NM = "";

				while (iterator.hasNext()) {
					FileItem item = (FileItem) iterator.next();
					if (!item.isFormField() && item.getSize() > 0) {

						int pos = item.getName().lastIndexOf(".");
						String ext = item.getName().substring(pos);

						long curr = System.currentTimeMillis(); // 또는 System.nanoTime();
						SimpleDateFormat sdf2 = new SimpleDateFormat("yyyyMMdd_HHmmssSSS");
						String time = sdf2.format(new Date(curr));
						V_FILE_NAME = item.getName();
						V_FILE_IN_SYSTEM_NM = "S_EX_FNS_" + time + ext;

						//로컬용
						//File file = new File("D:\\TEST\\" + V_FILE_IN_SYSTEM_NM);

						//서버용
						File file = new File("/data/S_EX_FNS/" + V_FILE_IN_SYSTEM_NM);

						request.setAttribute("file", file);
						item.write(file);
						item.delete();

						FileInputStream fis = new FileInputStream(file);
						XSSFWorkbook workbook = new XSSFWorkbook(fis);
						int rowindex = 0;
						int columnindex = 0;

						XSSFSheet sheet = workbook.getSheetAt(0);
						int rows = sheet.getPhysicalNumberOfRows();

						for (rowindex = 3; rowindex < rows; rowindex++) {
							//행을읽는다
							XSSFRow row = sheet.getRow(rowindex);
							
                            String V_ETD = "";
                            String V_INVOICE_NO = "";
                            String V_TOT_AMT = "0";
                            String V_XCHG_RT = "1";
                            String V_ZERO_1 = "0";
                            String V_ZERO_2 = "0";
                            String V_ZERO_3 = "0";
                            String V_ZERO_4 = "0";
                            String V_ZERO_5 = "0";
                            String V_ZERO_6 = "0";
                            String V_ZERO_7 = "0";
                            String V_ZERO_8 = "0";
                            String V_ZERO_9 = "0";
                            String V_ZERO_10 = "0";
                            String V_ZERO_11 = "0";
                            String V_ZERO_12 = "0";
                            String V_ZERO_13 = "0";
                            String V_ZERO_14 = "0";
                            String V_ZERO_15 = "0";
                            String V_ZERO_16 = "0";
                            String V_VAT_1 = "0";
                            String V_VAT_2 = "0";
                            String V_VAT_3 = "0";
                            String V_VAT_4 = "0";
                            String V_VAT_5 = "0";
                            String V_VAT_6 = "0";
                            String V_VAT_7 = "0";
                            String V_VAT_8 = "0";
                            String V_VAT_9 = "0";
                            String V_ETC  = "0";
                            String V_TAX_AMT = "0";
                            
							if (row != null) {
								//셀의 수
								int cells = row.getPhysicalNumberOfCells();
								subObject = new JSONObject();
								
								if (V_GLOBIS_YN.equals("N")) {
								for (columnindex = 0; columnindex <= 47; columnindex++) {
									//셀값을 읽는다s
									XSSFCell cell = row.getCell(columnindex);
									String value = "";
									//셀이 빈값일경우를 위한 널체크
									if (cell == null) {
										continue;
									} else {
										//타입별로 내용 읽기
										switch (cell.getCellType()) {
											case XSSFCell.CELL_TYPE_NUMERIC:
												if (DateUtil.isCellDateFormatted(cell)) {
													Date date = cell.getDateCellValue();
													value = new SimpleDateFormat("yyyy-MM-dd").format(date);
												} else {
													cell.setCellType(XSSFCell.CELL_TYPE_STRING);
													value = cell.getStringCellValue();
												}
												break;
											case XSSFCell.CELL_TYPE_STRING:
												value = cell.getStringCellValue();
												break;
										}

										switch (columnindex) {
											case 0: // ETD
												subObject.put("ETD", value);
												V_ETD = value;
												break;
											case 3: // 인보이스번호
												subObject.put("INVOICE_NO", value);
												V_INVOICE_NO = value;
												break;
											case 7: // 환율
												subObject.put("XCHG_RT", value);
												V_XCHG_RT = value;
												break;
												
											case 8:
												subObject.put("ZERO_1", value);
												V_ZERO_1 = value;
												break;

											case 10:
												subObject.put("ZERO_2", value);
												V_ZERO_2 = value;
												break;

											case 12:
												subObject.put("ZERO_3", value);
												V_ZERO_3 = value;
												break;
											
											case 14:
												subObject.put("ZERO_4", value);
												V_ZERO_4 = value;
												break;
												
											case 15:
												subObject.put("ZERO_5", value);
												V_ZERO_5 = value;
												break;

											case 16:
												subObject.put("ZERO_6", value);
												V_ZERO_6 = value;
												break;
											
											case 18:
												subObject.put("ZERO_7", value);
												V_ZERO_7 = value;
												break;
											
											case 19:
												subObject.put("ZERO_8", value);
												V_ZERO_8 = value;
												break;
											
											case 21:
												subObject.put("VAT_1", value);
												V_VAT_1 = value;
												break;
											
											case 22:
												subObject.put("VAT_2", value);
												V_VAT_2 = value;
												break;
												
											case 23:
												subObject.put("ZERO_9", value);
												V_ZERO_9 = value;
												break;
												
											case 25:
												subObject.put("VAT_3", value);
												V_VAT_3 = value;
												break;
												
											case 26:
												subObject.put("VAT_4", value);
												V_VAT_4 = value;
												break;
												
											case 27:
												subObject.put("VAT_5", value);
												V_VAT_5 = value;
												break;
												
											case 28:
												subObject.put("VAT_6", value);
												V_VAT_6 = value;
												break;
												
											case 29:
												subObject.put("VAT_7", value);
												V_VAT_7 = value;
												break;
												
											case 30:
												subObject.put("VAT_8", value);
												V_VAT_8 = value;
												break;
												
											case 31:
												subObject.put("ZERO_10", value);
												V_ZERO_10 = value;
												break;
												
											case 33:
												subObject.put("ZERO_11", value);
												V_ZERO_11 = value;
												break;
												
											case 35:
												subObject.put("ZERO_12", value);
												V_ZERO_12 = value;
												break;
												
											case 37:
												subObject.put("ZERO_13", value);
												V_ZERO_13 = value;
												break;
												
											case 39:
												subObject.put("ZERO_14", value);
												V_ZERO_14 = value;
												break;
												
											case 41:
												subObject.put("ZERO_15", value);
												V_ZERO_15 = value;
												break;
												
											case 43:
												subObject.put("ZERO_16", value);
												V_ZERO_16 = value;
												break;
												
											case 45:
												subObject.put("VAT_9", value);
												V_VAT_9 = value;
												break;
											
											case 46:
												subObject.put("ETC", value);
												V_ETC = value;
												break;
												
											case 47:
												subObject.put("TAX_AMT", value);
												V_TAX_AMT = value;
												break;
												
											default:
												break;
										}
									}
								}
								} else {
									for (columnindex = 0; columnindex <= 19; columnindex++) {
										//셀값을 읽는다s
										XSSFCell cell = row.getCell(columnindex);
										String value = "";
										//셀이 빈값일경우를 위한 널체크
										if (cell == null) {
											continue;
										} else {
											//타입별로 내용 읽기
											switch (cell.getCellType()) {
												case XSSFCell.CELL_TYPE_NUMERIC:
													if (DateUtil.isCellDateFormatted(cell)) {
														Date date = cell.getDateCellValue();
														value = new SimpleDateFormat("yyyy-MM-dd").format(date);
													} else {
														cell.setCellType(XSSFCell.CELL_TYPE_STRING);
														value = cell.getStringCellValue();
													}
													break;
												case XSSFCell.CELL_TYPE_STRING:
													value = cell.getStringCellValue();
													break;
											}

											switch (columnindex) {
												case 3: // 인보이스번호
													subObject.put("INVOICE_NO", value);
													V_INVOICE_NO = value;
													break;
												case 7: // 환율
													subObject.put("XCHG_RT", value);
													V_XCHG_RT = value;
													break;
													
												case 8:
													subObject.put("ZERO_1", value);
													V_ZERO_1 = value;
													break;

												case 10:
													subObject.put("ZERO_2", value);
													V_ZERO_2 = value;
													break;

												case 12:
													subObject.put("ZERO_3", value);
													V_ZERO_3 = value;
													break;
												
												case 14:
													subObject.put("ZERO_4", value);
													V_ZERO_4 = value;
													break;
													
												case 15:
													subObject.put("ZERO_5", value);
													V_ZERO_5 = value;
													break;

												case 16:
													subObject.put("ZERO_6", value);
													V_ZERO_6 = value;
													break;
												
												case 18:
													subObject.put("ZERO_7", value);
													V_ZERO_7 = value;
													break;
												
												case 19:
													subObject.put("ETC", value);
													V_ETC = value;
													break;
													
												default:
													break;
											}
										}
									}
								}
								cs = conn.prepareCall("call USP_S_EX_FNS_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
								cs.setString(1, "I_EX_" + V_GLOBIS_YN);//V_TYPE 
								cs.setString(2, V_COMP_ID);//V_COMP_ID 
								cs.setString(3, "");//V_INV_NO 
								cs.setString(4, V_INVOICE_NO);//V_INVOICE_NO 
								cs.setString(5, "");//V_S_BP_CD 
								cs.setString(6, "");//V_S_BP_NM 
								cs.setString(7, "");//V_CFM_DT 
								cs.setString(8, "");//V_CFM_DT_TO 
								cs.setString(9, "");//V_TEMP_GL_NO 
								cs.setString(10, "");//V_PRM_RATES
								cs.setString(11, "");//V_PRM_AMT 
								cs.setString(12, "");//V_TOT_AMT
								cs.setString(13, V_XCHG_RT);//V_XCHG_RT
								cs.setString(14, V_ZERO_1);//V_ZERO_1 
								cs.setString(15, V_ZERO_2);//V_ZERO_2 
								cs.setString(16, V_ZERO_3);//V_ZERO_3 
								cs.setString(17, V_ZERO_4);//V_ZERO_4 
								cs.setString(18, V_ZERO_5);//V_ZERO_5 
								cs.setString(19, V_ZERO_6);//V_ZERO_6 
								cs.setString(20, V_ZERO_7);//V_ZERO_7 
								cs.setString(21, V_ZERO_8);//V_ZERO_8 
								cs.setString(22, V_ZERO_9);//V_ZERO_9 
								cs.setString(23, V_ZERO_10);//V_ZERO_10 
								cs.setString(24, V_ZERO_11);//V_ZERO_11 
								cs.setString(25, V_ZERO_12);//V_ZERO_12 
								cs.setString(26, V_ZERO_13);//V_ZERO_13 
								cs.setString(27, V_ZERO_14);//V_ZERO_14 
								cs.setString(28, V_ZERO_15);//V_ZERO_15 
								cs.setString(29, V_ZERO_16);//V_ZERO_16 
								cs.setString(30, V_VAT_1);//V_VAT_1 
								cs.setString(31, V_VAT_2);//V_VAT_2 
								cs.setString(32, V_VAT_3);//V_VAT_3 
								cs.setString(33, V_VAT_4);//V_VAT_4 
								cs.setString(34, V_VAT_5);//V_VAT_5 
								cs.setString(35, V_VAT_6);//V_VAT_6 
								cs.setString(36, V_VAT_7);//V_VAT_7 
								cs.setString(37, V_VAT_8);//V_VAT_8 
								cs.setString(38, V_VAT_9);//V_VAT_9 
								cs.setString(39, V_ETC);//V_ETC 
								cs.setString(40, "");//V_TAX_AMT
								cs.setString(41, "");//V_TEMP1
								cs.setString(42, V_ETD);//V_TEMP2
								cs.setString(43, V_USR_ID);//V_USR_ID
								cs.registerOutParameter(44, com.tmax.tibero.TbTypes.CURSOR);
								cs.executeQuery();
								
								jsonArray.add(subObject);
							}
							jsonObject.put("resultList", jsonArray);
						}

					}
				}
			}
			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("CP")) {
			
			Path filePath = Paths.get("/data/S_BL_DOC/" + V_FILE_IN_SYSTEM_NM2);
		    Path filePathToMove = Paths.get("/data/apache-tomcat-8.0.52/webapps/ROOT/web/" + V_FILE_IN_SYSTEM_NM2);
		    boolean pathExists = Files.exists(filePath, new LinkOption[] {LinkOption.NOFOLLOW_LINKS});
		    boolean pathExistsToMove = Files.exists(filePathToMove, new LinkOption[] {LinkOption.NOFOLLOW_LINKS});
		    
		    if((pathExists == true) && (pathExistsToMove == false)) {
		    	Files.copy(filePath, filePathToMove);
		    }
			
			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print("success");
			pw.flush();
			pw.close();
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
	}
%>
