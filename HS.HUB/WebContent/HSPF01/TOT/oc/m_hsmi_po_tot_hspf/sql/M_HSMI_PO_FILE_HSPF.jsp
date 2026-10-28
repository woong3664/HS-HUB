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
		String V_COMP_ID = "HSMI";
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID");
		String V_PO_NO = request.getParameter("V_PO_NO") == null ? "" : request.getParameter("V_PO_NO");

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
						V_FILE_IN_SYSTEM_NM = "M_HSMI_" + time + ext;

						//로컬용
						//File file = new File("D:\\TEST\\" + V_FILE_IN_SYSTEM_NM);

						//서버용
						File file = new File("/data/M_HSMI/" + V_FILE_IN_SYSTEM_NM);

						request.setAttribute("file", file);
						item.write(file);
						item.delete();

						FileInputStream fis = new FileInputStream(file);
						XSSFWorkbook workbook = new XSSFWorkbook(fis);
						int rowindex = 0;
						int columnindex = 0;

						XSSFSheet sheet = workbook.getSheetAt(0);
						int rows = sheet.getPhysicalNumberOfRows();
						
						Loop1 :
						for (rowindex = 4; rowindex < rows; rowindex++) {
							//행을읽는다
							XSSFRow row = sheet.getRow(rowindex);
							
							//여기서부터 진행해야 한다
							String V_BP_ITEM_CD = "";
							String V_BP_ITEM_NM = "";
							String V_REQ_QTY = "";
							String V_STK_QTY = "";
							String V_PIP_QTY = "";
							String V_TOT_QTY1 = "";
							String V_CUR_STK_DAY = "";
							String V_WEEK_QTY1 = "";
							String V_WEEK_QTY2 = "";
							String V_WEEK_QTY3 = "";
							String V_WEEK_QTY4 = "";
							String V_TOT_QTY2 = "";
							String V_STK_AFT_PLAN = "";

							if (row != null) {
								//셀의 수
								int cells = row.getPhysicalNumberOfCells();
								subObject = new JSONObject();
								Loop2 :
								for (columnindex = 0; columnindex <= cells; columnindex++) {
									//셀값을 읽는다
									XSSFCell cell = row.getCell(columnindex);
									String value = "";
									
									if (cell == null && columnindex == 0) {
										break Loop1;
									}
									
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
											case XSSFCell.CELL_TYPE_FORMULA:
												cell.setCellType(XSSFCell.CELL_TYPE_STRING);
												value = cell.getStringCellValue();
												break;
										}
										
										switch (columnindex) {
											case 0: // RM CODE
												subObject.put("BP_ITEM_CD", value);
												V_BP_ITEM_CD = value;
												break;
											case 3: // RM NAME
												subObject.put("BP_ITEM_NM", value);
												V_BP_ITEM_NM = value;
												break;
											case 5: // OCT_RDQ
												if (value.equals("-") || value.equals("")) {
													value = "0";
												}
												subObject.put("REQ_QTY", value);
												V_REQ_QTY = value;
												break;
											case 6: // STK_QTY
												if (value.equals("-") || value.equals("")) {
													value = "0";
												}
												subObject.put("STK_QTY", value);
												V_STK_QTY = value;
												break;
											case 7: // PIP_QTY
												if (value.equals("-") || value.equals("")) {
													value = "0";
												}
												subObject.put("PIP_QTY", value);
												V_PIP_QTY = value;
												break;
											case 8: // TOT_QTY1
												if (value.equals("-") || value.equals("")) {
													value = "0";
												}
												subObject.put("TOT_QTY1", value);
												V_TOT_QTY1 = value;
												break;
											case 9: // CUR_STK_DAY
												if (value.equals("-") || value.equals("")) {
													value = "0";
												}
												subObject.put("CUR_STK_DAY", value);
												V_CUR_STK_DAY = value;
												break;
											case 11: // WEEK_QTY1
												if (value.equals("-") || value.equals("")) {
													value = "0";
												}
												subObject.put("WEEK_QTY1", value);
												V_WEEK_QTY1 = value;
												break;
											case 14: // WEEK_QTY2
												if (value.equals("-") || value.equals("")) {
													value = "0";
												}
												subObject.put("WEEK_QTY2", value);
												V_WEEK_QTY2 = value;
												break;
											case 17: // WEEK_QTY3
												if (value.equals("-") || value.equals("")) {
													value = "0";
												}
												subObject.put("WEEK_QTY3", value);
												V_WEEK_QTY3 = value;
												break;
											case 20: // WEEK_QTY4
												if (value.equals("-") || value.equals("")) {
													value = "0";
												}
												subObject.put("WEEK_QTY4", value);
												V_WEEK_QTY4 = value;
												break;
											case 23: // TOT_QTY2
												if (value.equals("-") || value.equals("")) {
													value = "0";
												}
												subObject.put("TOT_QTY2", value);
												V_TOT_QTY2 = value;
												break;
											case 26: // STK_AFT_PLAN
												if (value.equals("-") || value.equals("")) {
													value = "0";
												}
												subObject.put("STK_AFT_PLAN", value);
												V_STK_AFT_PLAN = value;
												break;
											default:
												break;
										}
									}
								}
								/* cs = conn.prepareCall("call USP_003_M_B_SUPP_PRC_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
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
								} */
								if (!V_TOT_QTY2.equals("0")) {
									jsonArray.add(subObject);
								}
							}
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
