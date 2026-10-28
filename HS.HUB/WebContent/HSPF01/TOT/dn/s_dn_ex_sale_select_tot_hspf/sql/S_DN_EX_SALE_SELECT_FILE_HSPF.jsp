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
		String V_YYYY = request.getParameter("V_YYYY") == null || request.getParameter("V_YYYY").equals("") ? "" : request.getParameter("V_YYYY").toString().substring(0, 4);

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
						V_FILE_IN_SYSTEM_NM = "BP_PLAN_" + time + ext;

						//로컬용
						//File file = new File("D:\\TEST\\" + V_FILE_IN_SYSTEM_NM);

						//서버용
						File file = new File("/data/BP_PLAN/" + V_FILE_IN_SYSTEM_NM);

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
							
							String V_S_BP_CD = "";
							String V_S_BP_NM = "";
							String V_M_BP_CD = "";
							String V_M_BP_NM = "";
							String V_ITEM_GROUP_TYPE = "";
							String V_ITEM_CD = "";
							String V_ITEM_NM = "";
							String V_PLAN_XCH_RATE = "";
							String V_PLAN_M_PRC = "";
							String V_PLAN_S_PRC = "";
							String V_PLAN_M1 = "";
							String V_PLAN_M2 = "";
							String V_PLAN_M3 = "";
							String V_PLAN_M4 = "";
							String V_PLAN_M5 = "";
							String V_PLAN_M6 = "";
							String V_PLAN_M7 = "";
							String V_PLAN_M8 = "";
							String V_PLAN_M9 = "";
							String V_PLAN_M10 = "";
							String V_PLAN_M11 = "";
							String V_PLAN_M12 = "";
							String cell_flag = "F";

							if (row != null) {
								//셀의 수
								int cells = row.getPhysicalNumberOfCells();
								subObject = new JSONObject();
								for (columnindex = 0; columnindex <= 20; columnindex++) {
									//셀값을 읽는다
									XSSFCell cell = row.getCell(columnindex);
									String value = "";
									//셀이 빈값일경우를 위한 널체크
									if (cell == null) {
										continue;
									} else {
										cell_flag = "T";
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
											case 0: //매출처코드
												subObject.put("S_BP_CD", value);
												V_S_BP_CD = value;
												break;
												
											case 1: //매출처명
												subObject.put("S_BP_NM", value);
												V_S_BP_NM = value;
												break;
												
											case 2: //매입처코드
												subObject.put("M_BP_CD", value);
												V_M_BP_CD = value;
												break;
												
											case 3: //매입처명
												subObject.put("M_BP_NM", value);
												V_M_BP_NM = value;
												break;
												
											case 4:	//품목군
												subObject.put("ITEM_GROUP_TYPE", value);
												V_ITEM_GROUP_TYPE = value;
												break;
												
											case 5:	//품목코드
												subObject.put("ITEM_CD", value);
												V_ITEM_CD = value;
												break;
												
											case 6: //품목명
												subObject.put("ITEM_NM", value);
												V_ITEM_NM = value;
												break;
												
											case 7: //사업계획환율(1년주기로 바뀜)
												subObject.put("PLAN_XCH_RATE", value);
												V_PLAN_XCH_RATE = value;
												break;
												
											case 8: //사업계획매입단가(1년주기로 바뀜)
												subObject.put("PLAN_M_PRC", value);
												V_PLAN_M_PRC = value;
												break;
												
											case 9: //사업계획매출단가(1년주기로 바뀜)
												subObject.put("PLAN_S_PRC", value);
												V_PLAN_S_PRC = value;
												break;

											case 10:
												subObject.put("PLAN_M1", value);
												V_PLAN_M1 = value;
												break;
												
											case 11:
												subObject.put("PLAN_M2", value);
												V_PLAN_M2 = value;
												break;
												
											case 12:
												subObject.put("PLAN_M3", value);
												V_PLAN_M3 = value;
												break;
												
											case 13:
												subObject.put("PLAN_M4", value);
												V_PLAN_M4 = value;
												break;
												
											case 14:
												subObject.put("PLAN_M5", value);
												V_PLAN_M5 = value;
												break;
												
											case 15:
												subObject.put("PLAN_M6", value);
												V_PLAN_M6 = value;
												break;
												
											case 16:
												subObject.put("PLAN_M7", value);
												V_PLAN_M7 = value;
												break;
												
											case 17:
												subObject.put("PLAN_M8", value);
												V_PLAN_M8 = value;
												break;
												
											case 18:
												subObject.put("PLAN_M9", value);
												V_PLAN_M9 = value;
												break;
												
											case 19:
												subObject.put("PLAN_M10", value);
												V_PLAN_M10 = value;
												break;
												
											case 20:
												subObject.put("PLAN_M11", value);
												V_PLAN_M11 = value;
												break;
												
											case 21:
												subObject.put("PLAN_M12", value);
												V_PLAN_M12 = value;
												break;

											default:
												break;
										}
									}
								}
								if (cell_flag.equals("T") && (!V_S_BP_NM.equals("") || !V_M_BP_NM.equals("") || !V_ITEM_CD.equals(""))) {
									
									cs = conn.prepareCall("call USP_003_S_DN_EX_SALE_SELECT_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
									cs.setString(1, V_COMP_ID);//V_COMP_ID
									cs.setString(2, V_TYPE);//V_TYPE
									cs.setString(3, "");//V_PN_NO
									cs.setString(4, "");//V_PN_SEQ
									cs.setString(5, V_YYYY);//V_YYYY
									cs.setString(6, V_S_BP_CD);//V_S_BP_CD
									cs.setString(7, V_S_BP_NM);//V_S_BP_NM
									cs.setString(8, V_M_BP_CD);//V_M_BP_CD
									cs.setString(9, V_M_BP_NM);//V_M_BP_NM
									cs.setString(10, V_ITEM_CD);//V_ITEM_CD
									cs.setString(11, V_ITEM_NM);//V_ITEM_NM
									cs.setString(12, V_PLAN_M1);//V_PLAN_M1
									cs.setString(13, V_PLAN_M2);//V_PLAN_M2
									cs.setString(14, V_PLAN_M3);//V_PLAN_M3
									cs.setString(15, V_PLAN_M4);//V_PLAN_M4
									cs.setString(16, V_PLAN_M5);//V_PLAN_M5
									cs.setString(17, V_PLAN_M6);//V_PLAN_M6
									cs.setString(18, V_PLAN_M7);//V_PLAN_M7
									cs.setString(19, V_PLAN_M8);//V_PLAN_M8
									cs.setString(20, V_PLAN_M9);//V_PLAN_M9
									cs.setString(21, V_PLAN_M10);//V_PLAN_M10
									cs.setString(22, V_PLAN_M11);//V_PLAN_M11
									cs.setString(23, V_PLAN_M12);//V_PLAN_M12
									cs.setString(24, V_PLAN_M_PRC);//V_PLAN_M_PRC
									cs.setString(25, V_PLAN_S_PRC);//V_PLAN_S_PRC
									cs.setString(26, V_PLAN_XCH_RATE);//V_ACT_M_PRC
									cs.setString(27, "");//V_ACT_S_PRC
									cs.setString(28, "");//V_NOT_CFM_DN
									cs.setString(29, V_ITEM_GROUP_TYPE);//V_ITEM_GROUP_TYPE
									cs.setString(30, V_USR_ID);//V_USR_ID
									cs.registerOutParameter(31, com.tmax.tibero.TbTypes.CURSOR);
									cs.executeQuery();
									
									rs = (ResultSet) cs.getObject(31);
									
									if (rs.next()) {
										subObject.put("MSG_OUT", rs.getString("MSG_OUT"));
									}
									
									jsonArray.add(subObject);
								}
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
