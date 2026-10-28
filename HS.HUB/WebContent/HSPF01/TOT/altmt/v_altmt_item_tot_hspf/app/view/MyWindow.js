Ext.define('V_ALTMT_ITEM_TOT_HSPF.view.MyWindow', {
	extend : 'Ext.window.Window',
	alias : 'widget.mywindow',

	requires: [
        'V_ALTMT_ITEM_TOT_HSPF.view.MyWindowViewModel',
        'Ext.container.Container',
        'Ext.form.Label',
        'Ext.form.field.File',
        'Ext.button.Button'
    ],

	viewModel : {
		type : 'mywindow'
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
		width : 720,
		bodyPadding : 10,
		id : 'item1',
		items : [ {
			xtype : 'filefield',
			name : 'file',
			id : 'fileName1',
			fieldLabel : '첨부파일(TDS)',
			labelWidth : 120,
			width : 700,
			msgTarget : 'side',
			allowBlank : false,
			buttonText : '파일첨부',
			emptyText : '첨부파일을 끌어다 놓거나 파일첨부 버튼을 클릭해주세요',
			listeners : {
				afterrender : function(object) {
					//input type="file" 태그 속성중  multiple이라는 속성 추가
					object.fileInputEl.set({
						multiple : 'multiple'
					});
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

					var form = this.up('form').getForm();
					if (form.isValid()) {
						var V_ITEM_CD = Ext.getCmp('V_ITEM_CD').getValue();
						var V_SEQ = 0;
						var V_DOC_TYPE = 'TDS';
						var V_DOC_SEQ = 1;
						var V_COMP_ID = parent.Ext.getCmp('GCOMP_ID').getValue();
						var V_USR_ID = parent.Ext.getCmp('GUSER_ID').getValue();
						var params = 'V_TYPE=I&V_ITEM_CD=' + V_ITEM_CD + '&V_SEQ=' + V_SEQ + '&V_DOC_TYPE=' + V_DOC_TYPE + '&V_DOC_SEQ=' + V_DOC_SEQ + '&V_COMP_ID=' + V_COMP_ID + '&V_USR_ID=' + V_USR_ID;

						form.submit({
							url : 'sql/V_ALTMT_ITEM_TOT_HSPF_FILE.jsp?' + params,
							waitMsg : 'Uploading your file...',

							success : function(fp, res) {
								var fileStore = Ext.getStore('FileStore');
								fileStore.removeAll();
								fileStore.load({
									params : {
										V_TYPE : 'S',
										V_COMP_ID : V_COMP_ID,
										V_ITEM_CD : V_ITEM_CD,
										V_SEQ : V_SEQ,
										V_DOC_TYPE : V_DOC_TYPE,
										V_USR_ID : V_USR_ID,
									},
									callback : function(records, operations, success) {
										var filePreview = '';
										for (var i = 0; i < records.length; i++) {
											filePreview += records[i].get('FILE_NM') + '<br>';
										}

										var qText = '';
										if (filePreview.length == 0) {
											qText = '없음';
										} else {
											qText = filePreview;
										}

										Ext.tip.QuickTipManager.register({
											target : V_DOC_TYPE, // Target button's ID
											title : '<span style=\'color:#9CFFFA\'>첨부파일현황</span>', // QuickTip Header
											text : qText,
											dismissDelay : 10000
										// Hide after 10 seconds hover
										});

										// Ext.getCmp(V_DOC_TYPE).setText(V_DOC_TYPE + '[ ' + records.length + ' ]');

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
										V_ITEM_CD : V_ITEM_CD,
										V_SEQ : V_SEQ,
										V_DOC_TYPE : V_DOC_TYPE,
										V_USR_ID : V_USR_ID,
									},
									callback : function(records, operations, success) {
										var filePreview = '';
										for (var i = 0; i < records.length; i++) {
											filePreview += records[i].get('FILE_NM') + '<br>';
										}

										if (filePreview.length == 0) {
											qText = '없음';
										} else {
											qText = filePreview;
										}

										var qText = filePreview;
										Ext.tip.QuickTipManager.register({
											target : V_DOC_TYPE, // Target button's ID
											title : '<span style=\'color:#9CFFFA\'>첨부파일현황</span>', // QuickTip Header
											text : qText
										});

										// Ext.getCmp(V_DOC_TYPE).setText(V_DOC_TYPE + '[ ' + records.length + ' ]');

										Ext.toast({
											title : ' ',
											timeout : 1000,
											html : '파일첨부완료',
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
			},
			drop : function(e) {
				var store = Ext.create('Ext.data.Store', {
					fields : [ 'name', 'size', 'file', 'status' ]
				});

				e.stopEvent();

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

						var V_ITEM_CD = Ext.getCmp('V_ITEM_CD').getValue();
						var V_SEQ = 0;
						var V_DOC_TYPE = 'TDS';
						var V_DOC_SEQ = 1;
						var V_COMP_ID = parent.Ext.getCmp('GCOMP_ID').getValue();
						var V_USR_ID = parent.Ext.getCmp('GUSER_ID').getValue();

						var params = 'V_TYPE=I&V_ITEM_CD=' + V_ITEM_CD + '&V_SEQ=' + V_SEQ + '&V_DOC_TYPE=' + V_DOC_TYPE + '&V_DOC_SEQ=' + V_DOC_SEQ + '&V_COMP_ID=' + V_COMP_ID + '&V_USR_ID=' + V_USR_ID;

						var xhr = new XMLHttpRequest();
						var fd = new FormData();
						fd.append("serverTimeDiff", 0);
						xhr.open("POST", 'sql/V_ALTMT_ITEM_TOT_HSPF_FILE.jsp?' + params, false);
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
						V_ITEM_CD : V_ITEM_CD,
						V_SEQ : V_SEQ,
						V_DOC_TYPE : V_DOC_TYPE,
						V_USR_ID : V_USR_ID,
					},
					callback : function(records, operations, success) {
						var filePreview = '';
						for (var i = 0; i < records.length; i++) {
							filePreview += records[i].get('FILE_NM') + '<br>';
						}

						var qText = '';
						if (filePreview.length == 0) {
							qText = '없음';
						} else {
							qText = filePreview;
						}

						Ext.tip.QuickTipManager.register({
							target : V_DOC_TYPE, // Target button's ID
							title : '<span style=\'color:#9CFFFA\'>첨부파일현황</span>', // QuickTip Header
							text : qText,
							dismissDelay : 10000
						// Hide after 10 seconds hover
						});

						// Ext.getCmp(V_DOC_TYPE).setText(V_DOC_TYPE + '[ ' + records.length + ' ]');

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
		xtype : 'form',
		width : 450,
		bodyPadding : 10,
		id : 'item2',
		items : [ {
			xtype : 'filefield',
			name : 'file',
			id : 'fileName2',
			fieldLabel : '첨부파일(COA)',
			labelWidth : 120,
			width : 700,
			msgTarget : 'side',
			allowBlank : false,
			buttonText : '파일첨부',
			emptyText : '첨부파일을 끌어다 놓거나 파일첨부 버튼을 클릭해주세요',
			listeners : {
				afterrender : function(object) {
					//input type="file" 태그 속성중  multiple이라는 속성 추가
					object.fileInputEl.set({
						multiple : 'multiple'
					});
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

					var form = this.up('form').getForm();
					if (form.isValid()) {
						var V_ITEM_CD = Ext.getCmp('V_ITEM_CD').getValue();
						var V_SEQ = 0;
						var V_DOC_TYPE = 'COA';
						var V_DOC_SEQ = 2;
						var V_COMP_ID = parent.Ext.getCmp('GCOMP_ID').getValue();
						var V_USR_ID = parent.Ext.getCmp('GUSER_ID').getValue();
						var params = 'V_TYPE=I&V_ITEM_CD=' + V_ITEM_CD + '&V_SEQ=' + V_SEQ + '&V_DOC_TYPE=' + V_DOC_TYPE + '&V_DOC_SEQ=' + V_DOC_SEQ + '&V_COMP_ID=' + V_COMP_ID + '&V_USR_ID=' + V_USR_ID;

						form.submit({
							url : 'sql/V_ALTMT_ITEM_TOT_HSPF_FILE.jsp?' + params,
							waitMsg : 'Uploading your file...',

							success : function(fp, res) {
								var fileStore = Ext.getStore('FileStore');
								fileStore.removeAll();
								fileStore.load({
									params : {
										V_TYPE : 'S',
										V_COMP_ID : V_COMP_ID,
										V_ITEM_CD : V_ITEM_CD,
										V_SEQ : V_SEQ,
										V_DOC_TYPE : V_DOC_TYPE,
										V_USR_ID : V_USR_ID,
									},
									callback : function(records, operations, success) {
										var filePreview = '';
										for (var i = 0; i < records.length; i++) {
											filePreview += records[i].get('FILE_NM') + '<br>';
										}

										var qText = '';
										if (filePreview.length == 0) {
											qText = '없음';
										} else {
											qText = filePreview;
										}

										Ext.tip.QuickTipManager.register({
											target : V_DOC_TYPE, // Target button's ID
											title : '<span style=\'color:#9CFFFA\'>첨부파일현황</span>', // QuickTip Header
											text : qText,
											dismissDelay : 10000
										// Hide after 10 seconds hover
										});

										// Ext.getCmp(V_DOC_TYPE).setText(V_DOC_TYPE + '[ ' + records.length + ' ]');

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
										V_ITEM_CD : V_ITEM_CD,
										V_SEQ : V_SEQ,
										V_DOC_TYPE : V_DOC_TYPE,
										V_USR_ID : V_USR_ID,
									},
									callback : function(records, operations, success) {
										var filePreview = '';
										for (var i = 0; i < records.length; i++) {
											filePreview += records[i].get('FILE_NM') + '<br>';
										}

										if (filePreview.length == 0) {
											qText = '없음';
										} else {
											qText = filePreview;
										}

										var qText = filePreview;
										Ext.tip.QuickTipManager.register({
											target : V_DOC_TYPE, // Target button's ID
											title : '<span style=\'color:#9CFFFA\'>첨부파일현황</span>', // QuickTip Header
											text : qText
										});

										// Ext.getCmp(V_DOC_TYPE).setText(V_DOC_TYPE + '[ ' + records.length + ' ]');

										Ext.toast({
											title : ' ',
											timeout : 1000,
											html : '파일첨부완료',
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
			},
			drop : function(e) {
				var store = Ext.create('Ext.data.Store', {
					fields : [ 'name', 'size', 'file', 'status' ]
				});

				e.stopEvent();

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

						var V_ITEM_CD = Ext.getCmp('V_ITEM_CD').getValue();
						var V_SEQ = 0;
						var V_DOC_TYPE = 'COA';
						var V_DOC_SEQ = 2;
						var V_COMP_ID = parent.Ext.getCmp('GCOMP_ID').getValue();
						var V_USR_ID = parent.Ext.getCmp('GUSER_ID').getValue();

						var params = 'V_TYPE=I&V_ITEM_CD=' + V_ITEM_CD + '&V_SEQ=' + V_SEQ + '&V_DOC_TYPE=' + V_DOC_TYPE + '&V_DOC_SEQ=' + V_DOC_SEQ + '&V_COMP_ID=' + V_COMP_ID + '&V_USR_ID=' + V_USR_ID;

						var xhr = new XMLHttpRequest();
						var fd = new FormData();
						fd.append("serverTimeDiff", 0);
						xhr.open("POST", 'sql/V_ALTMT_ITEM_TOT_HSPF_FILE.jsp?' + params, false);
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
						V_ITEM_CD : V_ITEM_CD,
						V_SEQ : V_SEQ,
						V_DOC_TYPE : V_DOC_TYPE,
						V_USR_ID : V_USR_ID,
					},
					callback : function(records, operations, success) {
						var filePreview = '';
						for (var i = 0; i < records.length; i++) {
							filePreview += records[i].get('FILE_NM') + '<br>';
						}

						var qText = '';
						if (filePreview.length == 0) {
							qText = '없음';
						} else {
							qText = filePreview;
						}

						Ext.tip.QuickTipManager.register({
							target : V_DOC_TYPE, // Target button's ID
							title : '<span style=\'color:#9CFFFA\'>첨부파일현황</span>', // QuickTip Header
							text : qText,
							dismissDelay : 10000
						// Hide after 10 seconds hover
						});

						// Ext.getCmp(V_DOC_TYPE).setText(V_DOC_TYPE + '[ ' + records.length + ' ]');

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
		xtype : 'form',
		width : 450,
		bodyPadding : 10,
		id : 'item3',
		items : [ {
			xtype : 'filefield',
			name : 'file',
			id : 'fileName3',
			fieldLabel : '첨부파일(MSDS)',
			labelWidth : 120,
			width : 700,
			msgTarget : 'side',
			allowBlank : false,
			//                anchor: '40%',
			buttonText : '파일첨부',
			emptyText : '첨부파일을 끌어다 놓거나 파일첨부 버튼을 클릭해주세요',
			listeners : {
				afterrender : function(object) {
					//input type="file" 태그 속성중  multiple이라는 속성 추가
					object.fileInputEl.set({
						multiple : 'multiple'
					});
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

					var form = this.up('form').getForm();
					if (form.isValid()) {
						var V_ITEM_CD = Ext.getCmp('V_ITEM_CD').getValue();
						var V_SEQ = 0;
						var V_DOC_TYPE = 'MSDS';
						var V_DOC_SEQ = 3;
						var V_COMP_ID = parent.Ext.getCmp('GCOMP_ID').getValue();
						var V_USR_ID = parent.Ext.getCmp('GUSER_ID').getValue();
						var params = 'V_TYPE=I&V_ITEM_CD=' + V_ITEM_CD + '&V_SEQ=' + V_SEQ + '&V_DOC_TYPE=' + V_DOC_TYPE + '&V_DOC_SEQ=' + V_DOC_SEQ + '&V_COMP_ID=' + V_COMP_ID + '&V_USR_ID=' + V_USR_ID;
						form.submit({
							url : 'sql/V_ALTMT_ITEM_TOT_HSPF_FILE.jsp?' + params,
							waitMsg : 'Uploading your file...',

							success : function(fp, res) {
								var fileStore = Ext.getStore('FileStore');
								fileStore.removeAll();
								fileStore.load({
									params : {
										V_TYPE : 'S',
										V_COMP_ID : V_COMP_ID,
										V_ITEM_CD : V_ITEM_CD,
										V_SEQ : V_SEQ,
										V_DOC_TYPE : V_DOC_TYPE,
										V_USR_ID : V_USR_ID,
									},
									callback : function(records, operations, success) {
										var filePreview = '';
										for (var i = 0; i < records.length; i++) {
											filePreview += records[i].get('FILE_NM') + '<br>';
										}

										var qText = '';
										if (filePreview.length == 0) {
											qText = '없음';
										} else {
											qText = filePreview;
										}

										Ext.tip.QuickTipManager.register({
											target : V_DOC_TYPE, // Target button's ID
											title : '<span style=\'color:#9CFFFA\'>첨부파일현황</span>', // QuickTip Header
											text : qText,
											dismissDelay : 10000
										// Hide after 10 seconds hover
										});

										// Ext.getCmp(V_DOC_TYPE).setText(V_DOC_TYPE + '[ ' + records.length + ' ]');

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
										V_ITEM_CD : V_ITEM_CD,
										V_SEQ : V_SEQ,
										V_DOC_TYPE : V_DOC_TYPE,
										V_USR_ID : V_USR_ID,
									},
									callback : function(records, operations, success) {
										var filePreview = '';
										for (var i = 0; i < records.length; i++) {
											filePreview += records[i].get('FILE_NM') + '<br>';
										}

										if (filePreview.length == 0) {
											qText = '없음';
										} else {
											qText = filePreview;
										}

										var qText = filePreview;
										Ext.tip.QuickTipManager.register({
											target : V_DOC_TYPE, // Target button's ID
											title : '<span style=\'color:#9CFFFA\'>첨부파일현황</span>', // QuickTip Header
											text : qText
										});

										// Ext.getCmp(V_DOC_TYPE).setText(V_DOC_TYPE + '[ ' + records.length + ' ]');

										Ext.toast({
											title : ' ',
											timeout : 1000,
											html : '파일첨부완료',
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
			},
			drop : function(e) {
				var store = Ext.create('Ext.data.Store', {
					fields : [ 'name', 'size', 'file', 'status' ]
				});

				e.stopEvent();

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

						var V_ITEM_CD = Ext.getCmp('V_ITEM_CD').getValue();
						var V_SEQ = 0;
						var V_DOC_TYPE = 'MSDS';
						var V_DOC_SEQ = 3;
						var V_COMP_ID = parent.Ext.getCmp('GCOMP_ID').getValue();
						var V_USR_ID = parent.Ext.getCmp('GUSER_ID').getValue();

						var params = 'V_TYPE=I&V_ITEM_CD=' + V_ITEM_CD + '&V_SEQ=' + V_SEQ + '&V_DOC_TYPE=' + V_DOC_TYPE + '&V_DOC_SEQ=' + V_DOC_SEQ + '&V_COMP_ID=' + V_COMP_ID + '&V_USR_ID=' + V_USR_ID;
						var xhr = new XMLHttpRequest();
						var fd = new FormData();
						fd.append("serverTimeDiff", 0);
						xhr.open("POST", 'sql/V_ALTMT_ITEM_TOT_HSPF_FILE.jsp?' + params, false);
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
						V_ITEM_CD : V_ITEM_CD,
						V_SEQ : V_SEQ,
						V_DOC_TYPE : V_DOC_TYPE,
						V_USR_ID : V_USR_ID,
					},
					callback : function(records, operations, success) {
						var filePreview = '';
						for (var i = 0; i < records.length; i++) {
							filePreview += records[i].get('FILE_NM') + '<br>';
						}

						var qText = '';
						if (filePreview.length == 0) {
							qText = '없음';
						} else {
							qText = filePreview;
						}

						Ext.tip.QuickTipManager.register({
							target : V_DOC_TYPE, // Target button's ID
							title : '<span style=\'color:#9CFFFA\'>첨부파일현황</span>', // QuickTip Header
							text : qText,
							dismissDelay : 10000
						// Hide after 10 seconds hover
						});

						// Ext.getCmp(V_DOC_TYPE).setText(V_DOC_TYPE + '[ ' + records.length + ' ]');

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
		xtype : 'form',
		width : 450,
		bodyPadding : 10,
		id : 'item4',
		items : [ {
			xtype : 'filefield',
			name : 'file',
			id : 'fileName4',
			fieldLabel : '첨부파일(LOC)',
			labelWidth : 120,
			width : 700,
			msgTarget : 'side',
			allowBlank : false,
			//                anchor: '40%',
			buttonText : '파일첨부',
			emptyText : '첨부파일을 끌어다 놓거나 파일첨부 버튼을 클릭해주세요',
			listeners : {
				afterrender : function(object) {
					//input type="file" 태그 속성중  multiple이라는 속성 추가
					object.fileInputEl.set({
						multiple : 'multiple'
					});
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

					var form = this.up('form').getForm();
					if (form.isValid()) {
						var V_ITEM_CD = Ext.getCmp('V_ITEM_CD').getValue();
						var V_SEQ = 0;
						var V_DOC_TYPE = 'LOC';
						var V_DOC_SEQ = 4;
						var V_COMP_ID = parent.Ext.getCmp('GCOMP_ID').getValue();
						var V_USR_ID = parent.Ext.getCmp('GUSER_ID').getValue();
						var params = 'V_TYPE=I&V_ITEM_CD=' + V_ITEM_CD + '&V_SEQ=' + V_SEQ + '&V_DOC_TYPE=' + V_DOC_TYPE + '&V_DOC_SEQ=' + V_DOC_SEQ + '&V_COMP_ID=' + V_COMP_ID + '&V_USR_ID=' + V_USR_ID;
						form.submit({
							url : 'sql/V_ALTMT_ITEM_TOT_HSPF_FILE.jsp?' + params,
							waitMsg : 'Uploading your file...',

							success : function(fp, res) {
								var fileStore = Ext.getStore('FileStore');
								fileStore.removeAll();
								fileStore.load({
									params : {
										V_TYPE : 'S',
										V_COMP_ID : V_COMP_ID,
										V_ITEM_CD : V_ITEM_CD,
										V_SEQ : V_SEQ,
										V_DOC_TYPE : V_DOC_TYPE,
										V_USR_ID : V_USR_ID,
									},
									callback : function(records, operations, success) {
										var filePreview = '';
										for (var i = 0; i < records.length; i++) {
											filePreview += records[i].get('FILE_NM') + '<br>';
										}

										var qText = '';
										if (filePreview.length == 0) {
											qText = '없음';
										} else {
											qText = filePreview;
										}

										Ext.tip.QuickTipManager.register({
											target : V_DOC_TYPE, // Target button's ID
											title : '<span style=\'color:#9CFFFA\'>첨부파일현황</span>', // QuickTip Header
											text : qText,
											dismissDelay : 10000
										// Hide after 10 seconds hover
										});

										// Ext.getCmp(V_DOC_TYPE).setText(V_DOC_TYPE + '[ ' + records.length + ' ]');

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
										V_ITEM_CD : V_ITEM_CD,
										V_SEQ : V_SEQ,
										V_DOC_TYPE : V_DOC_TYPE,
										V_USR_ID : V_USR_ID,
									},
									callback : function(records, operations, success) {
										var filePreview = '';
										for (var i = 0; i < records.length; i++) {
											filePreview += records[i].get('FILE_NM') + '<br>';
										}

										if (filePreview.length == 0) {
											qText = '없음';
										} else {
											qText = filePreview;
										}

										var qText = filePreview;
										Ext.tip.QuickTipManager.register({
											target : V_DOC_TYPE, // Target button's ID
											title : '<span style=\'color:#9CFFFA\'>첨부파일현황</span>', // QuickTip Header
											text : qText
										});

										// Ext.getCmp(V_DOC_TYPE).setText(V_DOC_TYPE + '[ ' + records.length + ' ]');

										Ext.toast({
											title : ' ',
											timeout : 1000,
											html : '파일첨부완료',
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
			},
			drop : function(e) {
				var store = Ext.create('Ext.data.Store', {
					fields : [ 'name', 'size', 'file', 'status' ]
				});

				e.stopEvent();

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

						var V_ITEM_CD = Ext.getCmp('V_ITEM_CD').getValue();
						var V_SEQ = 0;
						var V_DOC_TYPE = 'LOC';
						var V_DOC_SEQ = 4;
						var V_COMP_ID = parent.Ext.getCmp('GCOMP_ID').getValue();
						var V_USR_ID = parent.Ext.getCmp('GUSER_ID').getValue();

						var params = 'V_TYPE=I&V_ITEM_CD=' + V_ITEM_CD + '&V_SEQ=' + V_SEQ + '&V_DOC_TYPE=' + V_DOC_TYPE + '&V_DOC_SEQ=' + V_DOC_SEQ + '&V_COMP_ID=' + V_COMP_ID + '&V_USR_ID=' + V_USR_ID;
						var xhr = new XMLHttpRequest();
						var fd = new FormData();
						fd.append("serverTimeDiff", 0);
						xhr.open("POST", 'sql/V_ALTMT_ITEM_TOT_HSPF_FILE.jsp?' + params, false);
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
						V_ITEM_CD : V_ITEM_CD,
						V_SEQ : V_SEQ,
						V_DOC_TYPE : V_DOC_TYPE,
						V_USR_ID : V_USR_ID,
					},
					callback : function(records, operations, success) {
						var filePreview = '';
						for (var i = 0; i < records.length; i++) {
							filePreview += records[i].get('FILE_NM') + '<br>';
						}

						var qText = '';
						if (filePreview.length == 0) {
							qText = '없음';
						} else {
							qText = filePreview;
						}

						Ext.tip.QuickTipManager.register({
							target : V_DOC_TYPE, // Target button's ID
							title : '<span style=\'color:#9CFFFA\'>첨부파일현황</span>', // QuickTip Header
							text : qText,
							dismissDelay : 10000
						// Hide after 10 seconds hover
						});

						// Ext.getCmp(V_DOC_TYPE).setText(V_DOC_TYPE + '[ ' + records.length + ' ]');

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
		xtype : 'form',
		width : 450,
		bodyPadding : 10,
		id : 'item5',
		items : [ {
			xtype : 'filefield',
			name : 'file',
			id : 'fileName5',
			fieldLabel : '첨부파일(COC)',
			labelWidth : 120,
			width : 700,
			msgTarget : 'side',
			allowBlank : false,
			//                anchor: '40%',
			buttonText : '파일첨부',
			emptyText : '첨부파일을 끌어다 놓거나 파일첨부 버튼을 클릭해주세요',
			listeners : {
				afterrender : function(object) {
					//input type="file" 태그 속성중  multiple이라는 속성 추가
					object.fileInputEl.set({
						multiple : 'multiple'
					});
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

					var form = this.up('form').getForm();
					if (form.isValid()) {
						var V_ITEM_CD = Ext.getCmp('V_ITEM_CD').getValue();
						var V_SEQ = 0;
						var V_DOC_TYPE = 'COC';
						var V_DOC_SEQ = 5;
						var V_COMP_ID = parent.Ext.getCmp('GCOMP_ID').getValue();
						var V_USR_ID = parent.Ext.getCmp('GUSER_ID').getValue();
						var params = 'V_TYPE=I&V_ITEM_CD=' + V_ITEM_CD + '&V_SEQ=' + V_SEQ + '&V_DOC_TYPE=' + V_DOC_TYPE + '&V_DOC_SEQ=' + V_DOC_SEQ + '&V_COMP_ID=' + V_COMP_ID + '&V_USR_ID=' + V_USR_ID;
						form.submit({
							url : 'sql/V_ALTMT_ITEM_TOT_HSPF_FILE.jsp?' + params,
							waitMsg : 'Uploading your file...',

							success : function(fp, res) {
								var fileStore = Ext.getStore('FileStore');
								fileStore.removeAll();
								fileStore.load({
									params : {
										V_TYPE : 'S',
										V_COMP_ID : V_COMP_ID,
										V_ITEM_CD : V_ITEM_CD,
										V_SEQ : V_SEQ,
										V_DOC_TYPE : V_DOC_TYPE,
										V_USR_ID : V_USR_ID,
									},
									callback : function(records, operations, success) {
										var filePreview = '';
										for (var i = 0; i < records.length; i++) {
											filePreview += records[i].get('FILE_NM') + '<br>';
										}

										var qText = '';
										if (filePreview.length == 0) {
											qText = '없음';
										} else {
											qText = filePreview;
										}

										Ext.tip.QuickTipManager.register({
											target : V_DOC_TYPE, // Target button's ID
											title : '<span style=\'color:#9CFFFA\'>첨부파일현황</span>', // QuickTip Header
											text : qText,
											dismissDelay : 10000
										// Hide after 10 seconds hover
										});

										// Ext.getCmp(V_DOC_TYPE).setText(V_DOC_TYPE + '[ ' + records.length + ' ]');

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
										V_ITEM_CD : V_ITEM_CD,
										V_SEQ : V_SEQ,
										V_DOC_TYPE : V_DOC_TYPE,
										V_USR_ID : V_USR_ID,
									},
									callback : function(records, operations, success) {
										var filePreview = '';
										for (var i = 0; i < records.length; i++) {
											filePreview += records[i].get('FILE_NM') + '<br>';
										}

										if (filePreview.length == 0) {
											qText = '없음';
										} else {
											qText = filePreview;
										}

										var qText = filePreview;
										Ext.tip.QuickTipManager.register({
											target : V_DOC_TYPE, // Target button's ID
											title : '<span style=\'color:#9CFFFA\'>첨부파일현황</span>', // QuickTip Header
											text : qText
										});

										// Ext.getCmp(V_DOC_TYPE).setText(V_DOC_TYPE + '[ ' + records.length + ' ]');

										Ext.toast({
											title : ' ',
											timeout : 1000,
											html : '파일첨부완료',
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
			},
			drop : function(e) {
				var store = Ext.create('Ext.data.Store', {
					fields : [ 'name', 'size', 'file', 'status' ]
				});

				e.stopEvent();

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

						var V_ITEM_CD = Ext.getCmp('V_ITEM_CD').getValue();
						var V_SEQ = 0;
						var V_DOC_TYPE = 'COC';
						var V_DOC_SEQ = 5;
						var V_COMP_ID = parent.Ext.getCmp('GCOMP_ID').getValue();
						var V_USR_ID = parent.Ext.getCmp('GUSER_ID').getValue();

						var params = 'V_TYPE=I&V_ITEM_CD=' + V_ITEM_CD + '&V_SEQ=' + V_SEQ + '&V_DOC_TYPE=' + V_DOC_TYPE + '&V_DOC_SEQ=' + V_DOC_SEQ + '&V_COMP_ID=' + V_COMP_ID + '&V_USR_ID=' + V_USR_ID;
						var xhr = new XMLHttpRequest();
						var fd = new FormData();
						fd.append("serverTimeDiff", 0);
						xhr.open("POST", 'sql/V_ALTMT_ITEM_TOT_HSPF_FILE.jsp?' + params, false);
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
						V_ITEM_CD : V_ITEM_CD,
						V_SEQ : V_SEQ,
						V_DOC_TYPE : V_DOC_TYPE,
						V_USR_ID : V_USR_ID,
					},
					callback : function(records, operations, success) {
						var filePreview = '';
						for (var i = 0; i < records.length; i++) {
							filePreview += records[i].get('FILE_NM') + '<br>';
						}

						var qText = '';
						if (filePreview.length == 0) {
							qText = '없음';
						} else {
							qText = filePreview;
						}

						Ext.tip.QuickTipManager.register({
							target : V_DOC_TYPE, // Target button's ID
							title : '<span style=\'color:#9CFFFA\'>첨부파일현황</span>', // QuickTip Header
							text : qText,
							dismissDelay : 10000
						// Hide after 10 seconds hover
						});

						// Ext.getCmp(V_DOC_TYPE).setText(V_DOC_TYPE + '[ ' + records.length + ' ]');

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
		xtype : 'form',
		width : 450,
		bodyPadding : 10,
		id : 'item6',
		items : [ {
			xtype : 'filefield',
			name : 'file',
			id : 'fileName6',
			fieldLabel : '첨부파일(기타)',
			labelWidth : 120,
			width : 700,
			msgTarget : 'side',
			allowBlank : false,
			//                anchor: '40%',
			buttonText : '파일첨부',
			emptyText : '첨부파일을 끌어다 놓거나 파일첨부 버튼을 클릭해주세요',
			listeners : {
				afterrender : function(object) {
					//input type="file" 태그 속성중  multiple이라는 속성 추가
					object.fileInputEl.set({
						multiple : 'multiple'
					});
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

					var form = this.up('form').getForm();
					if (form.isValid()) {
						var V_ITEM_CD = Ext.getCmp('V_ITEM_CD').getValue();
						var V_SEQ = 0;
						var V_DOC_TYPE = '기타';
						var V_DOC_SEQ = 6;
						var V_COMP_ID = parent.Ext.getCmp('GCOMP_ID').getValue();
						var V_USR_ID = parent.Ext.getCmp('GUSER_ID').getValue();
						var params = 'V_TYPE=I&V_ITEM_CD=' + V_ITEM_CD + '&V_SEQ=' + V_SEQ + '&V_DOC_TYPE=' + V_DOC_TYPE + '&V_DOC_SEQ=' + V_DOC_SEQ + '&V_COMP_ID=' + V_COMP_ID + '&V_USR_ID=' + V_USR_ID;
						form.submit({
							url : 'sql/V_ALTMT_ITEM_TOT_HSPF_FILE.jsp?' + params,
							waitMsg : 'Uploading your file...',

							success : function(fp, res) {
								var fileStore = Ext.getStore('FileStore');
								fileStore.removeAll();
								fileStore.load({
									params : {
										V_TYPE : 'S',
										V_COMP_ID : V_COMP_ID,
										V_ITEM_CD : V_ITEM_CD,
										V_SEQ : V_SEQ,
										V_DOC_TYPE : V_DOC_TYPE,
										V_USR_ID : V_USR_ID,
									},
									callback : function(records, operations, success) {
										var filePreview = '';
										for (var i = 0; i < records.length; i++) {
											filePreview += records[i].get('FILE_NM') + '<br>';
										}

										var qText = '';
										if (filePreview.length == 0) {
											qText = '없음';
										} else {
											qText = filePreview;
										}

										Ext.tip.QuickTipManager.register({
											target : V_DOC_TYPE, // Target button's ID
											title : '<span style=\'color:#9CFFFA\'>첨부파일현황</span>', // QuickTip Header
											text : qText,
											dismissDelay : 10000
										// Hide after 10 seconds hover
										});

										// Ext.getCmp(V_DOC_TYPE).setText(V_DOC_TYPE + '[ ' + records.length + ' ]');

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
										V_ITEM_CD : V_ITEM_CD,
										V_SEQ : V_SEQ,
										V_DOC_TYPE : V_DOC_TYPE,
										V_USR_ID : V_USR_ID,
									},
									callback : function(records, operations, success) {
										var filePreview = '';
										for (var i = 0; i < records.length; i++) {
											filePreview += records[i].get('FILE_NM') + '<br>';
										}

										if (filePreview.length == 0) {
											qText = '없음';
										} else {
											qText = filePreview;
										}

										var qText = filePreview;
										Ext.tip.QuickTipManager.register({
											target : V_DOC_TYPE, // Target button's ID
											title : '<span style=\'color:#9CFFFA\'>첨부파일현황</span>', // QuickTip Header
											text : qText
										});

										// Ext.getCmp(V_DOC_TYPE).setText(V_DOC_TYPE + '[ ' + records.length + ' ]');

										Ext.toast({
											title : ' ',
											timeout : 1000,
											html : '파일첨부완료',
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
			},
			drop : function(e) {
				var store = Ext.create('Ext.data.Store', {
					fields : [ 'name', 'size', 'file', 'status' ]
				});

				e.stopEvent();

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

						var V_ITEM_CD = Ext.getCmp('V_ITEM_CD').getValue();
						var V_SEQ = 0;
						var V_DOC_TYPE = '기타';
						var V_DOC_SEQ = 6;
						var V_COMP_ID = parent.Ext.getCmp('GCOMP_ID').getValue();
						var V_USR_ID = parent.Ext.getCmp('GUSER_ID').getValue();

						var params = 'V_TYPE=I&V_ITEM_CD=' + V_ITEM_CD + '&V_SEQ=' + V_SEQ + '&V_DOC_TYPE=' + V_DOC_TYPE + '&V_DOC_SEQ=' + V_DOC_SEQ + '&V_COMP_ID=' + V_COMP_ID + '&V_USR_ID=' + V_USR_ID;
						var xhr = new XMLHttpRequest();
						var fd = new FormData();
						fd.append("serverTimeDiff", 0);
						xhr.open("POST", 'sql/V_ALTMT_ITEM_TOT_HSPF_FILE.jsp?' + params, false);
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
						V_ITEM_CD : V_ITEM_CD,
						V_SEQ : V_SEQ,
						V_DOC_TYPE : V_DOC_TYPE,
						V_USR_ID : V_USR_ID,
					},
					callback : function(records, operations, success) {
						var filePreview = '';
						for (var i = 0; i < records.length; i++) {
							filePreview += records[i].get('FILE_NM') + '<br>';
						}

						var qText = '';
						if (filePreview.length == 0) {
							qText = '없음';
						} else {
							qText = filePreview;
						}

						Ext.tip.QuickTipManager.register({
							target : V_DOC_TYPE, // Target button's ID
							title : '<span style=\'color:#9CFFFA\'>첨부파일현황</span>', // QuickTip Header
							text : qText,
							dismissDelay : 10000
						// Hide after 10 seconds hover
						});

						// Ext.getCmp(V_DOC_TYPE).setText(V_DOC_TYPE + '[ ' + records.length + ' ]');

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
		xtype : 'form',
		width : 450,
		bodyPadding : 10,
		id : 'item7',
		items : [ {
			xtype : 'filefield',
			name : 'file',
			id : 'fileName7',
			fieldLabel : '첨부파일(평가자료)',
			labelWidth : 120,
			width : 700,
			msgTarget : 'side',
			allowBlank : false,
			//                anchor: '40%',
			buttonText : '파일첨부',
			emptyText : '첨부파일을 끌어다 놓거나 파일첨부 버튼을 클릭해주세요',
			listeners : {
				afterrender : function(object) {
					//input type="file" 태그 속성중  multiple이라는 속성 추가
					object.fileInputEl.set({
						multiple : 'multiple'
					});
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

					var form = this.up('form').getForm();
					if (form.isValid()) {
						var V_ITEM_CD = Ext.getCmp('V_ITEM_CD').getValue();
						var V_SEQ = Ext.getCmp('V_SEQ').getValue();
						var V_DOC_TYPE = 'EVALUATE';
						var V_DOC_SEQ = 7;
						var V_COMP_ID = parent.Ext.getCmp('GCOMP_ID').getValue();
						var V_USR_ID = parent.Ext.getCmp('GUSER_ID').getValue();
						var params = 'V_TYPE=I&V_ITEM_CD=' + V_ITEM_CD + '&V_SEQ=' + V_SEQ + '&V_DOC_TYPE=' + V_DOC_TYPE + '&V_DOC_SEQ=' + V_DOC_SEQ + '&V_COMP_ID=' + V_COMP_ID + '&V_USR_ID=' + V_USR_ID;
						form.submit({
							url : 'sql/V_ALTMT_ITEM_TOT_HSPF_FILE.jsp?' + params,
							waitMsg : 'Uploading your file...',

							success : function(fp, res) {
								var fileStore = Ext.getStore('FileStore');
								fileStore.removeAll();
								fileStore.load({
									params : {
										V_TYPE : 'S',
										V_COMP_ID : V_COMP_ID,
										V_ITEM_CD : V_ITEM_CD,
										V_SEQ : V_SEQ,
										V_DOC_TYPE : V_DOC_TYPE,
										V_USR_ID : V_USR_ID,
									},
									callback : function(records, operations, success) {
										var filePreview = '';
										for (var i = 0; i < records.length; i++) {
											filePreview += records[i].get('FILE_NM') + '<br>';
										}

										var qText = '';
										if (filePreview.length == 0) {
											qText = '없음';
										} else {
											qText = filePreview;
										}

										Ext.tip.QuickTipManager.register({
											target : V_DOC_TYPE, // Target button's ID
											title : '<span style=\'color:#9CFFFA\'>첨부파일현황</span>', // QuickTip Header
											text : qText,
											dismissDelay : 10000
										// Hide after 10 seconds hover
										});

										// Ext.getCmp(V_DOC_TYPE).setText(V_DOC_TYPE + '[ ' + records.length + ' ]');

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
										V_ITEM_CD : V_ITEM_CD,
										V_SEQ : V_SEQ,
										V_DOC_TYPE : V_DOC_TYPE,
										V_USR_ID : V_USR_ID,
									},
									callback : function(records, operations, success) {
										var filePreview = '';
										for (var i = 0; i < records.length; i++) {
											filePreview += records[i].get('FILE_NM') + '<br>';
										}

										if (filePreview.length == 0) {
											qText = '없음';
										} else {
											qText = filePreview;
										}

										var qText = filePreview;
										Ext.tip.QuickTipManager.register({
											target : V_DOC_TYPE, // Target button's ID
											title : '<span style=\'color:#9CFFFA\'>첨부파일현황</span>', // QuickTip Header
											text : qText
										});

										// Ext.getCmp(V_DOC_TYPE).setText(V_DOC_TYPE + '[ ' + records.length + ' ]');

										Ext.toast({
											title : ' ',
											timeout : 1000,
											html : '파일첨부완료',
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
			},
			drop : function(e) {
				var store = Ext.create('Ext.data.Store', {
					fields : [ 'name', 'size', 'file', 'status' ]
				});

				e.stopEvent();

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

						var V_ITEM_CD = Ext.getCmp('V_ITEM_CD').getValue();
						var V_SEQ = Ext.getCmp('V_SEQ').getValue();
						var V_DOC_TYPE = 'EVALUATE';
						var V_DOC_SEQ = 7;
						var V_COMP_ID = parent.Ext.getCmp('GCOMP_ID').getValue();
						var V_USR_ID = parent.Ext.getCmp('GUSER_ID').getValue();

						var params = 'V_TYPE=I&V_ITEM_CD=' + V_ITEM_CD + '&V_SEQ=' + V_SEQ + '&V_DOC_TYPE=' + V_DOC_TYPE + '&V_DOC_SEQ=' + V_DOC_SEQ + '&V_COMP_ID=' + V_COMP_ID + '&V_USR_ID=' + V_USR_ID;
						var xhr = new XMLHttpRequest();
						var fd = new FormData();
						fd.append("serverTimeDiff", 0);
						xhr.open("POST", 'sql/V_ALTMT_ITEM_TOT_HSPF_FILE.jsp?' + params, false);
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
						V_ITEM_CD : V_ITEM_CD,
						V_SEQ : V_SEQ,
						V_DOC_TYPE : V_DOC_TYPE,
						V_USR_ID : V_USR_ID,
					},
					callback : function(records, operations, success) {
						var filePreview = '';
						for (var i = 0; i < records.length; i++) {
							filePreview += records[i].get('FILE_NM') + '<br>';
						}

						var qText = '';
						if (filePreview.length == 0) {
							qText = '없음';
						} else {
							qText = filePreview;
						}

						Ext.tip.QuickTipManager.register({
							target : V_DOC_TYPE, // Target button's ID
							title : '<span style=\'color:#9CFFFA\'>첨부파일현황</span>', // QuickTip Header
							text : qText,
							dismissDelay : 10000
						// Hide after 10 seconds hover
						});

						// Ext.getCmp(V_DOC_TYPE).setText(V_DOC_TYPE + '[ ' + records.length + ' ]');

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
	},{
		xtype : 'form',
		width : 450,
		bodyPadding : 10,
		id : 'item8',
		items : [ {
			xtype : 'filefield',
			name : 'file',
			id : 'fileName8',
			fieldLabel : '첨부파일(클레임)',
			labelWidth : 120,
			width : 700,
			msgTarget : 'side',
			allowBlank : false,
			//                anchor: '40%',
			buttonText : '파일첨부',
			emptyText : '첨부파일을 끌어다 놓거나 파일첨부 버튼을 클릭해주세요',
			listeners : {
				afterrender : function(object) {
					//input type="file" 태그 속성중  multiple이라는 속성 추가
					object.fileInputEl.set({
						multiple : 'multiple'
					});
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

					var form = this.up('form').getForm();
					if (form.isValid()) {
						var V_ITEM_CD = Ext.getCmp('V_ITEM_CD').getValue();
						var V_SEQ = Ext.getCmp('V_SEQ').getValue();
						var V_DOC_TYPE = 'CLAIM';
						var V_DOC_SEQ = 8;
						var V_COMP_ID = parent.Ext.getCmp('GCOMP_ID').getValue();
						var V_USR_ID = parent.Ext.getCmp('GUSER_ID').getValue();
						var params = 'V_TYPE=I&V_ITEM_CD=' + V_ITEM_CD + '&V_SEQ=' + V_SEQ + '&V_DOC_TYPE=' + V_DOC_TYPE + '&V_DOC_SEQ=' + V_DOC_SEQ + '&V_COMP_ID=' + V_COMP_ID + '&V_USR_ID=' + V_USR_ID;
						form.submit({
							url : 'sql/V_ALTMT_ITEM_TOT_HSPF_FILE.jsp?' + params,
							waitMsg : 'Uploading your file...',

							success : function(fp, res) {
								var fileStore = Ext.getStore('FileStore');
								fileStore.removeAll();
								fileStore.load({
									params : {
										V_TYPE : 'S',
										V_COMP_ID : V_COMP_ID,
										V_ITEM_CD : V_ITEM_CD,
										V_SEQ : V_SEQ,
										V_DOC_TYPE : V_DOC_TYPE,
										V_USR_ID : V_USR_ID,
									},
									callback : function(records, operations, success) {
										var filePreview = '';
										for (var i = 0; i < records.length; i++) {
											filePreview += records[i].get('FILE_NM') + '<br>';
										}

										var qText = '';
										if (filePreview.length == 0) {
											qText = '없음';
										} else {
											qText = filePreview;
										}

										Ext.tip.QuickTipManager.register({
											target : V_DOC_TYPE, // Target button's ID
											title : '<span style=\'color:#9CFFFA\'>첨부파일현황</span>', // QuickTip Header
											text : qText,
											dismissDelay : 10000
										// Hide after 10 seconds hover
										});

										// Ext.getCmp(V_DOC_TYPE).setText(V_DOC_TYPE + '[ ' + records.length + ' ]');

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
										V_ITEM_CD : V_ITEM_CD,
										V_SEQ : V_SEQ,
										V_DOC_TYPE : V_DOC_TYPE,
										V_USR_ID : V_USR_ID,
									},
									callback : function(records, operations, success) {
										var filePreview = '';
										for (var i = 0; i < records.length; i++) {
											filePreview += records[i].get('FILE_NM') + '<br>';
										}

										if (filePreview.length == 0) {
											qText = '없음';
										} else {
											qText = filePreview;
										}

										var qText = filePreview;
										Ext.tip.QuickTipManager.register({
											target : V_DOC_TYPE, // Target button's ID
											title : '<span style=\'color:#9CFFFA\'>첨부파일현황</span>', // QuickTip Header
											text : qText
										});

										// Ext.getCmp(V_DOC_TYPE).setText(V_DOC_TYPE + '[ ' + records.length + ' ]');

										Ext.toast({
											title : ' ',
											timeout : 1000,
											html : '파일첨부완료',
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
			},
			drop : function(e) {
				var store = Ext.create('Ext.data.Store', {
					fields : [ 'name', 'size', 'file', 'status' ]
				});

				e.stopEvent();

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

						var V_ITEM_CD = Ext.getCmp('V_ITEM_CD').getValue();
						var V_SEQ = Ext.getCmp('V_SEQ').getValue();
						var V_DOC_TYPE = 'CLAIM';
						var V_DOC_SEQ = 8;
						var V_COMP_ID = parent.Ext.getCmp('GCOMP_ID').getValue();
						var V_USR_ID = parent.Ext.getCmp('GUSER_ID').getValue();

						var params = 'V_TYPE=I&V_ITEM_CD=' + V_ITEM_CD + '&V_SEQ=' + V_SEQ + '&V_DOC_TYPE=' + V_DOC_TYPE + '&V_DOC_SEQ=' + V_DOC_SEQ + '&V_COMP_ID=' + V_COMP_ID + '&V_USR_ID=' + V_USR_ID;
						var xhr = new XMLHttpRequest();
						var fd = new FormData();
						fd.append("serverTimeDiff", 0);
						xhr.open("POST", 'sql/V_ALTMT_ITEM_TOT_HSPF_FILE.jsp?' + params, false);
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
						V_ITEM_CD : V_ITEM_CD,
						V_SEQ : V_SEQ,
						V_DOC_TYPE : V_DOC_TYPE,
						V_USR_ID : V_USR_ID,
					},
					callback : function(records, operations, success) {
						var filePreview = '';
						for (var i = 0; i < records.length; i++) {
							filePreview += records[i].get('FILE_NM') + '<br>';
						}

						var qText = '';
						if (filePreview.length == 0) {
							qText = '없음';
						} else {
							qText = filePreview;
						}

						Ext.tip.QuickTipManager.register({
							target : V_DOC_TYPE, // Target button's ID
							title : '<span style=\'color:#9CFFFA\'>첨부파일현황</span>', // QuickTip Header
							text : qText,
							dismissDelay : 10000
						// Hide after 10 seconds hover
						});

						// Ext.getCmp(V_DOC_TYPE).setText(V_DOC_TYPE + '[ ' + records.length + ' ]');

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
	},{
		xtype : 'form',
		width : 450,
		bodyPadding : 10,
		id : 'item9',
		items : [ {
			xtype : 'filefield',
			name : 'file',
			id : 'fileName9',
			fieldLabel : '첨부파일(카다로그)',
			labelWidth : 120,
			width : 700,
			msgTarget : 'side',
			allowBlank : false,
			//                anchor: '40%',
			buttonText : '파일첨부',
			emptyText : '첨부파일을 끌어다 놓거나 파일첨부 버튼을 클릭해주세요',
			listeners : {
				afterrender : function(object) {
					//input type="file" 태그 속성중  multiple이라는 속성 추가
					object.fileInputEl.set({
						multiple : 'multiple'
					});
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

					var form = this.up('form').getForm();
					if (form.isValid()) {
						var V_BP_CD = Ext.getCmp('V_BP_CD').getValue();
						var V_SEQ = 0;//Ext.getCmp('V_SEQ').getValue();
						var V_DOC_TYPE = 'CATALOG';
						var V_DOC_SEQ = 0;
						var V_COMP_ID = parent.Ext.getCmp('GCOMP_ID').getValue();
						var V_USR_ID = parent.Ext.getCmp('GUSER_ID').getValue();
						var params = 'V_TYPE=I&V_BP_CD=' + V_BP_CD + '&V_SEQ=' + V_SEQ + '&V_DOC_TYPE=' + V_DOC_TYPE + '&V_DOC_SEQ=' + V_DOC_SEQ + '&V_COMP_ID=' + V_COMP_ID + '&V_USR_ID=' + V_USR_ID;
						form.submit({
							url : 'sql/V_ALTMT_ITEM_TOT_HSPF_FILE.jsp?' + params,
							waitMsg : 'Uploading your file...',

							success : function(fp, res) {
								var fileStore = Ext.getStore('FileStore');
								fileStore.removeAll();
								fileStore.load({
									params : {
										V_TYPE : 'S',
										V_COMP_ID : V_COMP_ID,
										V_BP_CD : V_BP_CD,
										V_SEQ : V_SEQ,
										V_DOC_TYPE : V_DOC_TYPE,
										V_USR_ID : V_USR_ID,
									},
									callback : function(records, operations, success) {
										var filePreview = '';
										for (var i = 0; i < records.length; i++) {
											filePreview += records[i].get('FILE_NM') + '<br>';
										}

										var qText = '';
										if (filePreview.length == 0) {
											qText = '없음';
										} else {
											qText = filePreview;
										}

										Ext.tip.QuickTipManager.register({
											target : V_DOC_TYPE, // Target button's ID
											title : '<span style=\'color:#9CFFFA\'>첨부파일현황</span>', // QuickTip Header
											text : qText,
											dismissDelay : 10000
										// Hide after 10 seconds hover
										});

										// Ext.getCmp(V_DOC_TYPE).setText(V_DOC_TYPE + '[ ' + records.length + ' ]');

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
										V_SEQ : V_SEQ,
										V_DOC_TYPE : V_DOC_TYPE,
										V_USR_ID : V_USR_ID,
									},
									callback : function(records, operations, success) {
										var filePreview = '';
										for (var i = 0; i < records.length; i++) {
											filePreview += records[i].get('FILE_NM') + '<br>';
										}

										if (filePreview.length == 0) {
											qText = '없음';
										} else {
											qText = filePreview;
										}

										var qText = filePreview;
										Ext.tip.QuickTipManager.register({
											target : V_DOC_TYPE, // Target button's ID
											title : '<span style=\'color:#9CFFFA\'>첨부파일현황</span>', // QuickTip Header
											text : qText
										});

										// Ext.getCmp(V_DOC_TYPE).setText(V_DOC_TYPE + '[ ' + records.length + ' ]');

										Ext.toast({
											title : ' ',
											timeout : 1000,
											html : '파일첨부완료',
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
			},
			drop : function(e) {
				var store = Ext.create('Ext.data.Store', {
					fields : [ 'name', 'size', 'file', 'status' ]
				});

				e.stopEvent();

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

						var V_BP_CD = Ext.getCmp('V_BP_CD').getValue();
						var V_SEQ = 0;//Ext.getCmp('V_SEQ').getValue();
						var V_DOC_TYPE = 'CATALOG';
						var V_DOC_SEQ = 0;
						var V_COMP_ID = parent.Ext.getCmp('GCOMP_ID').getValue();
						var V_USR_ID = parent.Ext.getCmp('GUSER_ID').getValue();

						var params = 'V_TYPE=I&V_BP_CD=' + V_BP_CD + '&V_SEQ=' + V_SEQ + '&V_DOC_TYPE=' + V_DOC_TYPE + '&V_DOC_SEQ=' + V_DOC_SEQ + '&V_COMP_ID=' + V_COMP_ID + '&V_USR_ID=' + V_USR_ID;
						var xhr = new XMLHttpRequest();
						var fd = new FormData();
						fd.append("serverTimeDiff", 0);
						xhr.open("POST", 'sql/V_ALTMT_ITEM_TOT_HSPF_FILE.jsp?' + params, false);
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
						V_SEQ : V_SEQ,
						V_DOC_TYPE : V_DOC_TYPE,
						V_USR_ID : V_USR_ID,
					},
					callback : function(records, operations, success) {
						var filePreview = '';
						for (var i = 0; i < records.length; i++) {
							filePreview += records[i].get('FILE_NM') + '<br>';
						}

						var qText = '';
						if (filePreview.length == 0) {
							qText = '없음';
						} else {
							qText = filePreview;
						}

						Ext.tip.QuickTipManager.register({
							target : V_DOC_TYPE, // Target button's ID
							title : '<span style=\'color:#9CFFFA\'>첨부파일현황</span>', // QuickTip Header
							text : qText,
							dismissDelay : 10000
						// Hide after 10 seconds hover
						});

						// Ext.getCmp(V_DOC_TYPE).setText(V_DOC_TYPE + '[ ' + records.length + ' ]');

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
			margin : '0 3 0 5',
			glyph : 'xf056@FontAwesome',
			iconCls : 'grid-del-btn',
//			hidden : true,
		}, {
			xtype : 'label',
			flex : 1,
			dock : 'bottom',
			margin : '3 0 0 15',
			text : '※ 파일명을 더블클릭 하시면 다운로드가 시작됩니다.'
		} ],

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
			dataIndex : 'ITEM_CD',
			style : 'font-size: 12px; text-align: center; font-weight: bold;',
			hidden : true
		},{
			xtype : 'gridcolumn',
			dataIndex : 'BP_CD',
			style : 'font-size: 12px; text-align: center; font-weight: bold;',
			hidden : true
		}, {
			xtype : 'gridcolumn',
			dataIndex : 'SEQ',
			style : 'font-size: 12px; text-align: center; font-weight: bold;',
			text : 'SEQ',
			width : 100,
			hidden : true,
		}, {
			xtype : 'gridcolumn',
			dataIndex : 'DOC_TYPE',
			style : 'font-size: 12px; text-align: center; font-weight: bold;',
			text : '문서타입',
			width : 160
		}, {
			xtype : 'gridcolumn',
			dataIndex : 'DOC_SEQ',
			style : 'font-size: 12px; text-align: center; font-weight: bold;',
			text : 'DOC_SEQ',
			width : 100,
			hidden : true,
		}, {
			xtype : 'gridcolumn',
			dataIndex : 'FILE_NM',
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
	} ],

});