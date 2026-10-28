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
						V_FILE_IN_SYSTEM_NM = "M_B_PRC_" + time + ext;

						//로컬용
						//File file = new File("D:\\TEST\\" + V_FILE_IN_SYSTEM_NM);

						//서버용
						File file = new File("/data/M_B_PRC/" + V_FILE_IN_SYSTEM_NM);

						request.setAttribute("file", file);
						item.write(file);
						item.delete();

						FileInputStream fis = new FileInputStream(file);
						XSSFWorkbook workbook = new XSSFWorkbook(fis);
						int rowindex = 0;
						int columnindex = 0;

						XSSFSheet sheet = workbook.getSheetAt(0);
						int rows = sheet.getPhysicalNumberOfRows();

						for (rowindex = 2; rowindex < rows; rowindex++) {
							//행을읽는다
							XSSFRow row = sheet.getRow(rowindex);

							String V_M_BP_CD = "";
							String V_M_BP_NM = "";
							String V_IV_TYPE = "";
							String V_ITEM_CD = "";
							String V_ITEM_NM = "";
							String V_CUR = "";
							String V_VALID_DT = "";
							String V_REPORT_DT = "";
							String V_NEW_M_PRC = "";
							String V_OLD_M_PRC = "";

							if (row != null) {
								//셀의 수
								int cells = row.getPhysicalNumberOfCells();
								subObject = new JSONObject();
								for (columnindex = 0; columnindex <= cells; columnindex++) {
									//셀값을 읽는다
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
											case 0: // 매입처
												int m_bp_cd = Integer.parseInt(value);
												V_M_BP_CD = String.format("%05d", m_bp_cd);
												subObject.put("M_BP_CD", V_M_BP_CD);
												break;
											case 1: // 매입처명
												subObject.put("M_BP_NM", value);
												V_M_BP_NM = value;
												break;
												
											case 2:
												if (value.equals("국내")) {
													subObject.put("IV_TYPE", "DO");
													V_IV_TYPE = "DO";
												} else if (value.equals("로컬")) {
													subObject.put("IV_TYPE", "MLO");
													V_IV_TYPE = "MLO";
												} else if (value.equals("LOCAL")) {
													subObject.put("IV_TYPE", "MLO");
													V_IV_TYPE = "MLO";
												} else if (value.equals("MLO")) {
													subObject.put("IV_TYPE", "MLO");
													V_IV_TYPE = "MLO";
												} else if (value.equals("DO")) {
													subObject.put("IV_TYPE", "DO");
													V_IV_TYPE = "DO";
												} else {
													subObject.put("IV_TYPE", value);
													V_IV_TYPE = value;
												}
												break;

											case 3:
												subObject.put("ITEM_CD", value);
												V_ITEM_CD = value;
												break;

											case 4:
												subObject.put("ITEM_NM", value);
												V_ITEM_NM = value;
												break;
											
											case 5:
												subObject.put("CUR", value);
												V_CUR = value;
												break;
												
											case 6:
												if(value.length() < 10)
													value = value + "-01";
												subObject.put("VALID_DT", value);
												V_VALID_DT = value;
												break;
												
											case 7:
												if(value.length() < 10)
													value = value + "-01";
												subObject.put("REPORT_DT", value);
												V_REPORT_DT = value;
												break;

											case 8:
												subObject.put("NEW_M_PRC", value);
												V_NEW_M_PRC = value;
												break;

											default:
												break;
										}
									}
								}
								cs = conn.prepareCall("call USP_003_M_B_SUPP_PRC_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
								cs.setString(1, V_COMP_ID);//V_COMP_ID
								cs.setString(2, "PRC");//V_TYPE
								cs.setString(3, "");//V_PRC_NO
								cs.setString(4, V_IV_TYPE);//V_IV_TYPE			
								cs.setString(5, V_VALID_DT);//V_VALID_DT			
								cs.setString(6, V_M_BP_CD);//V_M_BP_CD
								cs.setString(7, V_M_BP_NM);//V_M_BP_NM			
								cs.setString(8, V_ITEM_CD);//V_ITEM_CD			
								cs.setString(9, V_ITEM_NM);	//V_ITEM_NM
								cs.setString(10, V_CUR);//V_CUR
								cs.setString(11, "");//V_M_PRC
								cs.setString(12, "");//V_TEMP1
								cs.setString(13, "");//V_SEL_MM_FR
								cs.setString(14, "");//V_SEL_MM_TO
								cs.setString(15, V_USR_ID);//V_USR_ID
								cs.registerOutParameter(16, com.tmax.tibero.TbTypes.CURSOR);
								cs.setString(17, "");//V_TEMP2
								cs.executeQuery();
								
								rs = (ResultSet) cs.getObject(16);
								
								String flag = "F";
								if (rs.next()) {
									subObject.put("OLD_M_PRC", rs.getString("OLD_M_PRC"));
									V_OLD_M_PRC = rs.getString("OLD_M_PRC");
									flag = "T";
								}
								
								if(flag.equals("F")) {
									subObject.put("OLD_M_PRC", "1");
									V_OLD_M_PRC = "1";
								}
								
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
