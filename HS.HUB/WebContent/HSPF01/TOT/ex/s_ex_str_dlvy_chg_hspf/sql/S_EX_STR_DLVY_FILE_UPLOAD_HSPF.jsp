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
<%@page import="java.math.BigDecimal"%>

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
		String V_YYYY = request.getParameter("V_YYYY") == null ? "" : request.getParameter("V_YYYY");
		String V_QUT_SEQ = request.getParameter("V_QUT_SEQ") == null ? "" : request.getParameter("V_QUT_SEQ");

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
						V_FILE_IN_SYSTEM_NM = "S_EX_FILE_" + time + ext;

						//로컬용
						//File file = new File("D:\\TEST\\" + V_FILE_IN_SYSTEM_NM);

						//서버용
						File file = new File("/data/S_EX_FILE/" + V_FILE_IN_SYSTEM_NM);

						request.setAttribute("file", file);
						item.write(file);
						item.delete();

						cs = conn.prepareCall("call USP_B_PORT_CHG_HDR_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
						cs.setString(1, V_COMP_ID);//V_COMP_ID
						cs.setString(2, "DA");//V_TYPE
						cs.setString(3, "");//V_CH_NO
						cs.setString(4, V_YYYY);//V_YYYY
						cs.setString(5, V_QUT_SEQ);//V_QUT_SEQ
						cs.setString(6, "");//V_FROM_NAT
						cs.setString(7, "");//V_LOAD_PORT
						cs.setString(8, "");//V_BS_STAT
						cs.setString(9, "");//V_US_STAT
						cs.setString(10, "");//V_GY_STAT
						cs.setString(11, "");//V_IC_STAT
						cs.setString(12, "");//V_BASE_AR_PORT
						cs.setString(13, "");//V_USE_20FT
						cs.setString(14, "");//V_USE_40FT
						cs.setString(15, V_USR_ID);//V_USR_ID
						cs.registerOutParameter(16, com.tmax.tibero.TbTypes.CURSOR);
						cs.executeQuery();

						FileInputStream fis = new FileInputStream(file);
						XSSFWorkbook workbook = new XSSFWorkbook(fis);
						int rowindex = 0;
						int columnindex = 0;

						XSSFSheet sheet = workbook.getSheetAt(0);
						int rows = sheet.getPhysicalNumberOfRows();

						for (rowindex = 4; rowindex < rows; rowindex++) {
							//행을읽는다
							XSSFRow row = sheet.getRow(rowindex);

							String V_CH_NO = "";
							String V_FROM_NAT = "";
							String V_LOAD_PORT = "";
							String V_BS_STAT = "";
							String V_US_STAT = "";
							String V_GY_STAT = "";
							String V_IC_STAT = "";
							String V_BASE_AR_PORT = "";
							String V_USE_20FT = "";
							String V_USE_40FT = "";
							String V_AR_PORT = "";
							String V_CONT_TYPE = "";
							String V_OCF = "";
							String V_LSS = "";
							String V_THC = "";
							String V_WFG = "";
							String V_DOC = "";
							String V_CCL = "";
							int count = 0;

							if (row != null) {
								//셀의 수
								int cells = row.getPhysicalNumberOfCells();
								subObject = new JSONObject();
								for (columnindex = 0; columnindex <= 57; columnindex++) {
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
													//cell.setCellType(XSSFCell.CELL_TYPE_STRING);
													//value = cell.getStringCellValue();
													double numericValue = cell.getNumericCellValue();
													BigDecimal bigDecimalValue = new BigDecimal(numericValue);
													value = bigDecimalValue.toPlainString();
												}
												break;
											case XSSFCell.CELL_TYPE_STRING:
												value = cell.getStringCellValue();
												break;
											case XSSFCell.CELL_TYPE_FORMULA:
												cell.setCellType(XSSFCell.CELL_TYPE_STRING);
												value = cell.getStringCellValue();
												break;
										}
										if (columnindex < 10) {
											switch (columnindex) {
												case 0:
													V_FROM_NAT = value.toUpperCase();
													break;
												case 1:
													V_LOAD_PORT = value.toUpperCase();
													break;
												case 2:
													V_BS_STAT = value;
													break;
												case 3:
													V_US_STAT = value;
													break;
												case 4:
													V_GY_STAT = value;
													break;
												case 5:
													V_IC_STAT = value;
													break;
												case 6:
													if (value.equals("부산")) {
														V_BASE_AR_PORT = "BS";
													} else if (value.equals("울산")) {
														V_BASE_AR_PORT = "US";
													} else if (value.equals("광양")) {
														V_BASE_AR_PORT = "GY";
													} else if (value.equals("인천")) {
														V_BASE_AR_PORT = "IC";
													}
													break;
												case 7:
													V_USE_20FT = value;
													break;
												case 8:
													V_USE_40FT = value;
													break;
												case 9:
													cs = conn.prepareCall("call USP_B_PORT_CHG_HDR_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
													cs.setString(1, V_COMP_ID);//V_COMP_ID
													cs.setString(2, "I");//V_TYPE
													cs.setString(3, "");//V_CH_NO
													cs.setString(4, V_YYYY);//V_YYYY
													cs.setString(5, V_QUT_SEQ);//V_QUT_SEQ
													cs.setString(6, V_FROM_NAT);//V_FROM_NAT
													cs.setString(7, V_LOAD_PORT);//V_LOAD_PORT
													cs.setString(8, V_BS_STAT);//V_BS_STAT
													cs.setString(9, V_US_STAT);//V_US_STAT
													cs.setString(10, V_GY_STAT);//V_GY_STAT
													cs.setString(11, V_IC_STAT);//V_IC_STAT
													cs.setString(12, V_BASE_AR_PORT);//V_BASE_AR_PORT
													cs.setString(13, V_USE_20FT);//V_USE_20FT
													cs.setString(14, V_USE_40FT);//V_USE_40FT
													cs.setString(15, V_USR_ID);//V_USR_ID
													cs.registerOutParameter(16, com.tmax.tibero.TbTypes.CURSOR);
													cs.executeQuery();
													rs = (ResultSet) cs.getObject(16);
													if (rs.next()) {
														V_CH_NO = rs.getString("CH_NO");
													}
													break;
											}
										} else {
											switch (count) {
												case 0:
													V_AR_PORT = "BS";
													V_CONT_TYPE = "20FT";
													break;
												case 1:
													V_AR_PORT = "BS";
													V_CONT_TYPE = "40FT";
													break;
												case 2:
													V_AR_PORT = "US";
													V_CONT_TYPE = "20FT";
													break;
												case 3:
													V_AR_PORT = "US";
													V_CONT_TYPE = "40FT";
													break;
												case 4:
													V_AR_PORT = "GY";
													V_CONT_TYPE = "20FT";
													break;
												case 5:
													V_AR_PORT = "GY";
													V_CONT_TYPE = "40FT";
													break;
												case 6:
													V_AR_PORT = "IC";
													V_CONT_TYPE = "20FT";
													break;
												case 7:
													V_AR_PORT = "IC";
													V_CONT_TYPE = "40FT";
													break;
											}
											switch ((columnindex-10)%6) {
												case 0:
													V_OCF = value;
													break;
												case 1:
													V_LSS = value;
													break;
												case 2:
													V_THC = value;
													break;
												case 3:
													V_WFG = value;
													break;
												case 4:
													V_DOC = value;
													break;
												case 5:
													V_CCL = value;
													
													cs = conn.prepareCall("call USP_B_PORT_CHG_DTL_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
													cs.setString(1, V_COMP_ID);//V_COMP_ID
													cs.setString(2, "I");//V_TYPE
													cs.setString(3, V_CH_NO);//V_CH_NO
													cs.setString(4, "");//V_CH_SEQ
													cs.setString(5, V_AR_PORT);//V_AR_PORT
													cs.setString(6, V_CONT_TYPE);//V_CONT_TYPE
													cs.setString(7, V_OCF);//V_OCF
													cs.setString(8, V_LSS);//V_LSS
													cs.setString(9, V_THC);//V_THC
													cs.setString(10, V_WFG);//V_WFG
													cs.setString(11, V_DOC);//V_DOC
													cs.setString(12, V_CCL);//V_CCL
													cs.setString(13, V_USR_ID);//V_USR_ID
													cs.registerOutParameter(14, com.tmax.tibero.TbTypes.CURSOR);
													cs.executeQuery();
													
													count++;
													break;
												default:
													break;
											}
										}
									}
								}
							}
						}
					}
				}
			}
			jsonObject.put("success", true);
			//jsonObject.put("resultList", jsonArray);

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
