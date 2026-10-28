Ext.define('MSDS_INS_TOT_HSPF.view.FileWindow', {
	extend : 'Ext.window.Window',
	alias : 'widget.filewindow',

	requires: [
        'MSDS_INS_TOT_HSPF.view.FileWindowViewModel',
        'Ext.container.Container',
        'Ext.form.Label',
        'Ext.form.field.File',
        'Ext.button.Button'
    ],

	viewModel : {
		type : 'filewindow'
	},
	height : 500,
	width : 700,
	title : '■ 첨부파일',
	modal : true,
	layout : {
		type : 'vbox',
		align : 'stretch'
	},
	items : [ {
		xtype : 'form',
		width : 400,
		bodyPadding : 10,
		items : [ {
			xtype : 'textfield',
			id : 'W_BP_CD',
			fieldLabel : 'W_BP_CD',
			maxWidth : 0,
			minWidth : 0,
			width : 0,
			hidden : true,
		}, {
			xtype : 'textfield',
			id : 'W_ITEM_CD',
			fieldLabel : 'W_ITEM_CD',
			maxWidth : 0,
			minWidth : 0,
			width : 0,
			hidden : true,
		}, {
			xtype : 'textfield',
			id : 'W_ITEM_NM',
			fieldLabel : 'W_ITEM_NM',
			maxWidth : 0,
			minWidth : 0,
			width : 0,
			hidden : true,
		}, {
			xtype : 'textfield',
			id : 'W_TYPE_CD',
			fieldLabel : 'W_TYPE_CD',
			maxWidth : 0,
			minWidth : 0,
			width : 0,
			hidden : true,
		}, {
			xtype : 'filefield',
			name : 'file',
			id : 'fileName1',
			fieldLabel : '파일',
			labelWidth : 120,
			msgTarget : 'side',
			allowBlank : false,
			anchor : '40%',
			buttonText : '파일첨부',
			listeners : {
				afterrender : function(object) {
					//input type="file" 태그 속성중  multiple이라는 속성 추가
					object.fileInputEl.set({
						multiple : 'multiple'
					});

					var V_ROLE_CD = parent.Ext.getCmp('GROLE_CD').getValue();
					if(V_ROLE_CD == 'ALTMT') {
						Ext.getCmp('fileDelBtn').setDisabled(true);
						Ext.getCmp('fileName1').setDisabled(true);
					}
				},
				drop : {
					fn : 'drop',
					element : 'el'
				},
				dragstart : {
					fn : 'dragstart',
					element : 'el'
				},
				dragenter : {
					fn : 'dragenter',
					element : 'el'
				},
				dragover : {
					fn : 'dragover',
					element : 'el'
				},
				dragleave : {
					fn : 'dragleave',
					element : 'el'
				},
				dragexit : {
					fn : 'dragexit',
					element : 'el'
				},
				change : function(object, value, eOpts) {
					var V_ROLE_CD = parent.Ext.getCmp('GROLE_CD').getValue();
					if(V_ROLE_CD == 'ALTMT') {
						console.log('업로드 안되야함1');
						Ext.toast({
							title : ' ',
							timeout : 1000,
							html : '업로드 권한이 없습니다.',
							style : 'text-align: center',
							align : 'd',
							width : 130,
						});
					} else {
						var form = this.up('form').getForm();
						if (form.isValid()) {
							var myGrid = Ext.getCmp('myGrid').getSelection()[0];
							var V_BP_CD = Ext.getCmp('W_BP_CD').getValue();
							var V_ITEM_CD = Ext.getCmp('W_ITEM_CD').getValue();
							var V_ITEM_NM = Ext.getCmp('W_ITEM_NM').getValue();
							var V_TYPE_CD = Ext.getCmp('W_TYPE_CD').getValue();
							var V_COMP_ID = parent.Ext.getCmp('GCOMP_ID').getValue();
							var V_USR_ID = parent.Ext.getCmp('GUSER_ID').getValue();
							
							V_ITEM_NM = V_ITEM_NM.replaceAll('#','%23');
							V_ITEM_NM = V_ITEM_NM.replaceAll('+','%2B');
							V_ITEM_NM = V_ITEM_NM.replaceAll('&','%26');
							V_ITEM_NM = V_ITEM_NM.replaceAll('%','%25');
							V_ITEM_NM = V_ITEM_NM.replaceAll(' ','%20');
							
							var params = 'V_TYPE=I&V_BP_CD=' + V_BP_CD + '&V_ITEM_CD=' + V_ITEM_CD + '&V_ITEM_NM=' + V_ITEM_NM + '&V_TYPE_CD=' + V_TYPE_CD + '&V_COMP_ID=' + V_COMP_ID + '&V_USR_ID=' + V_USR_ID;
							
							form.submit({
								url : 'sql/MSDS_FILE_INS_TOT_HSPF.jsp?' + params,
								waitMsg : 'Uploading your file...',

								success : function(fp, res) {
									var fileStore = Ext.getStore('FileStore');
									fileStore.removeAll();
									fileStore.load({
										params : {
											V_TYPE : 'S',
											V_COMP_ID : V_COMP_ID,
											V_BP_CD : V_BP_CD,
											V_ITEM_CD : V_ITEM_CD,
											V_TYPE_CD : V_TYPE_CD,
											V_USR_ID : V_USR_ID,
										},
										callback : function(records, operations, success) {
											Ext.toast({
												title : ' ',
												timeout : 1000,
												html : '파일첨부완료',
												style : 'text-align: center',
												align : 't',
												width : 130,
											});
										}
									});
									object.fileInputEl.set({
										multiple : 'multiple'
									});

								},
								failure : function(fp, o) {
									var fileStore = Ext.getStore('FileStore');
									fileStore.removeAll();
									fileStore.load({
										params : {
											V_TYPE : 'S',
											V_COMP_ID : V_COMP_ID,
											V_BP_CD : V_BP_CD,
											V_ITEM_CD : V_ITEM_CD,
											V_TYPE_CD : V_TYPE_CD,
											V_USR_ID : V_USR_ID,
										},
										callback : function(records, operations, success) {
											
											Ext.toast({
												
												title : ' ',
												timeout : 1000,
												html : '파일첨부실패',
												style : 'text-align: center',
												align : 'd',
												width : 130,
											});
										}
									});
									object.fileInputEl.set({
										multiple : 'multiple'
									});

								}

							});
						}
					}
				}
			},
			drop : function(e) {
				var store = Ext.create('Ext.data.Store', {
					fields : [ 'name', 'size', 'file', 'status' ]
				});
				var myGrid = Ext.getCmp('myGrid').getSelection()[0];

				e.stopEvent();
				
				var V_ROLE_CD = parent.Ext.getCmp('GROLE_CD').getValue();
				if(V_ROLE_CD == 'ALTMT') {
					console.log('업로드 안되야함2');
					Ext.toast({
						title : ' ',
						timeout : 1000,
						html : '업로드 권한이 없습니다.',
						style : 'text-align: center',
						align : 'd',
						width : 130,
					});
				} else {
					Ext.Array.forEach(Ext.Array.from(e.browserEvent.dataTransfer.files), function(file) {
						store.add({
							file : file,
							name : file.name,
							size : file.size,
							status : 'Ready'

						});
					});
					
					for (var i = 0; i < store.data.items.length; i++) {
						if (!(store.getData().getAt(i).data.status === "Uploaded")) {
							store.getData().getAt(i).data.status = "Uploading";
							store.getData().getAt(i).commit();

							var V_BP_CD = Ext.getCmp('W_BP_CD').getValue();
							var V_ITEM_CD = Ext.getCmp('W_ITEM_CD').getValue();
							var V_ITEM_NM = Ext.getCmp('W_ITEM_NM').getValue();
							var V_TYPE_CD = Ext.getCmp('W_TYPE_CD').getValue();
							var V_COMP_ID = parent.Ext.getCmp('GCOMP_ID').getValue();
							var V_USR_ID = parent.Ext.getCmp('GUSER_ID').getValue();

							V_ITEM_NM = V_ITEM_NM.replaceAll('#','%23');
							V_ITEM_NM = V_ITEM_NM.replaceAll('+','%2B');
							V_ITEM_NM = V_ITEM_NM.replaceAll('&','%26');
							V_ITEM_NM = V_ITEM_NM.replaceAll('%','%25');
							V_ITEM_NM = V_ITEM_NM.replaceAll(' ','%20');
							
							var params = 'V_TYPE=I&V_BP_CD=' + V_BP_CD + '&V_ITEM_CD=' + V_ITEM_CD + '&V_ITEM_NM=' + V_ITEM_NM + '&V_TYPE_CD=' + V_TYPE_CD + '&V_COMP_ID=' + V_COMP_ID + '&V_USR_ID=' + V_USR_ID;

							var xhr = new XMLHttpRequest();
							var fd = new FormData();
							fd.append("serverTimeDiff", 0);
							xhr.open("POST", 'sql/MSDS_FILE_INS_TOT_HSPF.jsp?' + params, false);
							fd.append('index', i);
							fd.append('file', store.getData().getAt(i).data.file);
							xhr.setRequestHeader("serverTimeDiff", 0);

							xhr.send(fd);
						}
					}

					var fileStore = Ext.getStore('FileStore');
					fileStore.removeAll();
					fileStore.load({
						params : {
							V_TYPE : 'S',
							V_COMP_ID : V_COMP_ID,
							V_BP_CD : V_BP_CD,
							V_ITEM_CD : V_ITEM_CD,
							V_TYPE_CD : V_TYPE_CD,
							V_USR_ID : V_USR_ID,
						},
						callback : function(records, operations, success) {

							Ext.toast({
								title : ' ',
								timeout : 1000,
								html : '파일첨부완료',
								style : 'text-align: center',
								align : 't',
								width : 130,
							});
						}
					});
				}
			},

			dragstart : function(e) {
				if (!e.browserEvent.dataTransfer || Ext.Array.from(e.browserEvent.dataTransfer.types).indexOf('Files') === -1) {
					return;
				}

				e.stopEvent();

				this.addCls('drag-over');
			},

			dragenter : function(e) {
				if (!e.browserEvent.dataTransfer || Ext.Array.from(e.browserEvent.dataTransfer.types).indexOf('Files') === -1) {
					return;
				}

				e.stopEvent();

				this.addCls('drag-over');
			},

			dragover : function(e) {
				if (!e.browserEvent.dataTransfer || Ext.Array.from(e.browserEvent.dataTransfer.types).indexOf('Files') === -1) {
					return;
				}

				e.stopEvent();

				this.addCls('drag-over');
			},

			dragleave : function(e) {
				var el = e.getTarget(), thisEl = this.getEl();

				e.stopEvent();

				if (el === thisEl.dom) {
					this.removeCls('drag-over');
					return;
				}

				while (el !== thisEl.dom && el && el.parentNode) {
					el = el.parentNode;
				}

				if (el !== thisEl.dom) {
					this.removeCls('drag-over');
				}
			},

			dragexit : function(e) {
				var el = e.getTarget(), thisEl = this.getEl();

				e.stopEvent();

				if (el === thisEl.dom) {
					this.removeCls('drag-over');
					return;
				}

				while (el !== thisEl.dom && el && el.parentNode) {
					el = el.parentNode;
				}

				if (el !== thisEl.dom) {
					this.removeCls('drag-over');
				}
			},
		}, ],
	}, {
		flex : 1,
		xtype : 'gridpanel',
		title : 'My Grid Panel',
		id : 'fileGrid',
		style : 'border: 1px solid lightgray; padding: 5px;',
		tbar : [ {
			id : 'fileDelBtn',
			text : '',
			margin : '0 3 0 -3',
			glyph : 'xf056@FontAwesome',
			iconCls : 'grid-del-btn',
		}, {
			xtype : 'label',
			flex : 1,
			dock : 'bottom',
			margin : '3 0 0 15',
			text : '※ 파일명을 더블클릭 하시면 다운로드가 시작됩니다.'
		}, {
			xtype : 'container',
			flex : 1
		}, {
			xtype : 'button',
			id : 'fileDownBtn',
			margin : '0 3 0 0',
			text : '선택항목내려받기',
			style : 'background-color: white; border: 0.5px solid #3367d6;',
			cls : 'blue-btn',
		}, ],

		store : 'FileStore',
		bodyBorder : false,
		header : false,
		columnLines : true,
		columns : [ {
			xtype : 'rownumberer',
		}, {
			xtype : 'gridcolumn',
			dataIndex : 'V_TYPE',
			style : 'font-size: 12px; text-align: center; font-weight: bold;',
			hidden : true
		}, {
			xtype : 'gridcolumn',
			dataIndex : 'BP_CD',
			style : 'font-size: 12px; text-align: center; font-weight: bold;',
			text : 'BP_CD',
			hidden : true,
		}, {
			xtype : 'gridcolumn',
			dataIndex : 'ITEM_CD',
			style : 'font-size: 12px; text-align: center; font-weight: bold;',
			text : 'ITEM_CD',
			hidden : true,
		}, {
			xtype : 'gridcolumn',
			dataIndex : 'TYPE_CD',
			style : 'font-size: 12px; text-align: center; font-weight: bold;',
			text : 'TYPE_CD',
			hidden : true,
		}, {
			xtype : 'gridcolumn',
			dataIndex : 'SEQ',
			style : 'font-size: 12px; text-align: center; font-weight: bold;',
			text : '순번',
			width : 100,
			renderer : function(value, metaData, record, rowIndex, colIndex, store, view) {
				var result = value;

				if (value == '0') {
					result = "CMS";
				}

				return result;
			},
		}, {
			xtype : 'gridcolumn',
			dataIndex : 'FILE_NAME',
			style : 'font-size: 12px; text-align: center; font-weight: bold;',
			text : '파일명',
			flex : 1
		}, {
			xtype : 'gridcolumn',
			dataIndex : 'INSRT_DT',
			style : 'font-size: 12px; text-align: center; font-weight: bold;',
			text : '업로드일시',
			width : 160,
		}, {
			xtype : 'gridcolumn',
			dataIndex : 'FILE_IN_SYSTEM_NM',
			style : 'font-size: 12px; text-align: center; font-weight: bold;',
			text : '파일명(hidden)',
			hidden : true
		}, ],
		selModel : {
			selType : 'checkboxmodel',
			listeners : {
				select : function(rowmodel, record, index, eOpts) {
					record.set('V_TYPE', 'R');
				},
				deselect : function(rowmodel, record, index, eOpts) {
					record.set('V_TYPE', '');
				}
			},
			mode : 'MULTI'
		},
	} ]

});