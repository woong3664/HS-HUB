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

							String V_YYYY = "";
							String V_SUB_NO = "";
							String V_ACC_NO = "";
							String V_ACC_SEQ = "";
							String V_ITEM_CD = "";
							String V_ITEM_CD2 = "";
							String V_ITEM_TYPE = "";
							String V_ED_NO = "";
							String V_ED_COL = "";
							String V_ED_ROW = "";
							String V_IM_DT = "";
							String V_CAPA = "";
							String V_UNIT = "";
							String V_PRICE = "";
							String V_HS_CD = "";
							String V_DUTY_TAX = "";
							String V_IN_TAX = "";
							String V_EDU_TAX = "";
							String V_SPC_TAX = "";
							String V_TOT_TAX = "";
							String V_REMARK = "";
							String V_DE_RATE = "";
							String V_REMAIN_QTY = "";
							String V_REMAIN_TAX = "";

							if (row != null) {
								//셀의 수
								int cells = row.getPhysicalNumberOfCells();
								subObject = new JSONObject();
								for (columnindex = 0; columnindex <= 23; columnindex++) {
									//셀값을 읽는다
									XSSFCell cell = row.getCell(columnindex);
									String value = "";
									//셀이 빈값일경우를 위한 널체크
									if (cell == null) {
										continue;
									} else {
										System.out.println(cell.getCellType());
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
										}

										switch (columnindex) {
											case 0: // 제출년도
												subObject.put("YYYY", value);
												V_YYYY = value;
												break;

											case 1: // 제출번호
												subObject.put("SUB_NO", value);
												V_SUB_NO = value;
												break;

											case 2: // 접수번호
												subObject.put("ACC_NO", value);
												V_ACC_NO = value;
												break;

											case 3:
												subObject.put("ACC_SEQ", value);
												V_ACC_SEQ = value;
												break;

											case 4:
												subObject.put("ITEM_CD", value);
												V_ITEM_CD = value;
												break;

											case 5:
												subObject.put("ITEM_CD2", value);
												V_ITEM_CD2 = value;
												break;

											case 6:
												subObject.put("ITEM_TYPE", value);
												V_ITEM_TYPE = value;
												break;

											case 7:
												subObject.put("ED_NO", value);
												V_ED_NO = value;
												break;

											case 8:
												subObject.put("ED_COL", value);
												V_ED_COL = value;
												break;

											case 9:
												subObject.put("ED_ROW", value);
												V_ED_ROW = value;
												break;

											case 10:
												subObject.put("IM_DT", value);
												V_IM_DT = value;
												break;

											case 11:
												subObject.put("CAPA", value);
												V_CAPA = value;
												break;

											case 12:
												subObject.put("UNIT", value);
												V_UNIT = value;
												break;

											case 13:
												subObject.put("PRICE", value);
												V_PRICE = value;
												break;

											case 14:
												subObject.put("HS_CD", value);
												V_HS_CD = value;
												break;

											case 15:
												subObject.put("DUTY_TAX", value);
												V_DUTY_TAX = value;
												break;

											case 16:
												subObject.put("IN_TAX", value);
												V_IN_TAX = value;
												break;

											case 17:
												subObject.put("EDU_TAX", value);
												V_EDU_TAX = value;
												break;

											case 18:
												subObject.put("SPC_TAX", value);
												V_SPC_TAX = value;
												break;

											case 19:
												subObject.put("TOT_TAX", value);
												V_TOT_TAX = value;
												break;

											case 20:
												subObject.put("REMARK", value);
												V_REMARK = value;
												break;

											case 21:
												subObject.put("DE_RATE", value);
												V_DE_RATE = value;
												break;

											case 22:
												subObject.put("REMAIN_QTY", value);
												V_REMAIN_QTY = value;
												break;

											case 23:
												subObject.put("REMAIN_TAX", value);
												V_REMAIN_TAX = value;
												break;

											default:
												break;
										}
									}
								}

								if (!((V_IM_DT.equals("") || V_IM_DT == null) && (V_ACC_NO.equals("") || V_ACC_NO == null) && (V_ACC_SEQ.equals("") || V_ACC_SEQ == null))) {
									cs = conn.prepareCall("call USP_003_S_EX_DUTY_REFUND_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
									cs.setString(1, V_COMP_ID);//V_COMP_ID
									cs.setString(2, V_TYPE);//V_TYPE
									cs.setString(3, "");//V_SEL_FR
									cs.setString(4, "");//V_SEL_TO			
									cs.setString(5, "");//V_BP_ALIAS			
									cs.setString(6, V_ITEM_CD);//V_ITEM_CD			
									cs.setString(7, "");//V_ITEM_NM			
									cs.setString(8, "");//V_IM_DT_FR			
									cs.setString(9, "");//V_IM_DT_TO
									cs.setString(10, V_ACC_NO);//V_ACC_NO
									cs.setString(11, V_ED_NO);//V_ED_NO
									cs.setString(12, V_YYYY);//V_YYYY
									cs.setString(13, V_SUB_NO);//V_SUB_NO
									cs.setString(14, V_ACC_SEQ);//V_ACC_SEQ
									cs.setString(15, V_ITEM_CD2);//V_ITEM_CD2
									cs.setString(16, V_ITEM_TYPE);//V_ITEM_TYPE
									cs.setString(17, V_ED_COL);//V_ED_COL
									cs.setString(18, V_ED_ROW);//V_ED_ROW
									cs.setString(19, V_IM_DT);//V_IM_DT
									cs.setString(20, V_CAPA);//V_CAPA
									cs.setString(21, V_UNIT);//V_UNIT
									cs.setString(22, V_PRICE);//V_PRICE
									cs.setString(23, V_HS_CD);//V_HS_CD
									cs.setString(24, V_DUTY_TAX);//V_DUTY_TAX
									cs.setString(25, V_IN_TAX);//V_IN_TAX
									cs.setString(26, V_EDU_TAX);//V_EDU_TAX
									cs.setString(27, V_SPC_TAX);//V_SPC_TAX
									cs.setString(28, V_TOT_TAX);//V_TOT_TAX
									cs.setString(29, V_REMARK);//V_REMARK
									cs.setString(30, V_DE_RATE);//V_DE_RATE
									cs.setString(31, V_REMAIN_QTY);//V_REMAIN_QTY
									cs.setString(32, V_REMAIN_TAX);//V_REMAIN_TAX
									cs.setString(33, "");//V_PARAM1
									cs.setString(34, "");//V_PARAM2
									cs.setString(35, "");//V_PARAM3
									cs.setString(36, "");//V_PARAM4
									cs.setString(37, V_USR_ID);//V_USR_ID
									cs.registerOutParameter(38, com.tmax.tibero.TbTypes.CURSOR);
									cs.executeQuery();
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
