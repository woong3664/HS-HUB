/*
 * 신규 제품 제안 첨부서류 패널 (MSDS / TDS / COA)  - 클래스명 Hub.NpFilePanel / xtype hubnpfilepanel
 *
 *   신규 제품 제안 / 제안 현황 / 승인 관리 세 화면의 상세 팝업이 같이 쓴다.
 *   서버는 공통 엔드포인트 /HSPF01/HUB/common/sql/HUB_NP_FILE.jsp 하나다.
 *   소싱 현황(hub_product) WinDetail 의 첨부 영역과 같은 동작을 컴포넌트로 묶었다.
 *
 *   사용
 *     requires: ['Hub.NpFilePanel']
 *     { xtype: 'hubnpfilepanel', itemId: 'filePanel', allowUpload: true }
 *     panel.setNpNo('NP26100001');      // 목록 조회
 *     panel.setEditable(true / false);  // 등록/삭제 경로 켜고 끄기
 *     panel.on('filechange', fn);       // 등록/삭제 후 (목록의 ☑ 표시 갱신용)
 *
 *   [allowUpload]
 *     업로드 폼(<form>)을 만들지 여부. 조회 전용 화면은 false 로 둔다.
 *     Ext.form.Panel 은 실제 <form> 을 렌더링하므로, 이 패널을 다른 폼 안에 넣으면서
 *     업로드 폼을 만들면 브라우저가 안쪽 <form> 을 제거해 업로드가 동작하지 않는다.
 *     allowUpload: true 로 쓸 때는 반드시 본문 폼과 형제 위치에 둔다.
 *
 *   권한/상태 판정은 프로시저(USP_HUB_NP_PROP_FILE_HSPF)가 한다. 화면 제어는 편의다.
 */
Ext.define('Hub.NpFilePanel', {
    extend: 'Ext.form.FieldSet',
    alias: 'widget.hubnpfilepanel',

    requires: [
        'Ext.form.Panel',
        'Ext.form.field.ComboBox',
        'Ext.form.field.File',
        'Ext.grid.Panel',
        'Ext.grid.column.Action'
    ],

    statics: {
        URL: '/HSPF01/HUB/common/sql/HUB_NP_FILE.jsp'
    },

    title: '첨부서류 (MSDS / TDS / COA)',
    layout: { type: 'vbox', align: 'stretch' },

    config: {
        npNo: '',
        editable: false
    },

    allowUpload: false,
    gridHeight: 170,

    initComponent: function () {
        var me = this;
        var URL = Hub.NpFilePanel.URL;

        me.fileStore = Ext.create('Ext.data.Store', {
            fields: [
                'NP_NO', 'TYPE_CD', 'TYPE_NM', 'SEQ',
                'FILE_NAME', 'INSRT_USR_ID', 'INSRT_DT',
                { name: 'FILE_SIZE', type: 'int' }
            ],
            proxy: {
                type: 'ajax',
                url: URL,
                actionMethods: { read: 'POST' },
                extraParams: { V_TYPE: 'S' },
                timeout: 120000,
                reader: {
                    type: 'json',
                    rootProperty: 'resultList',
                    successProperty: 'success',
                    messageProperty: 'message'
                }
            }
        });

        var items = [
            {
                xtype: 'component',
                itemId: 'fileHint',
                style: 'font-size:12px;color:#74819a;padding:2px 0 8px 0',
                html: ''
            }
        ];

        if (me.allowUpload) {
            items.push({
                /* 업로드 전용 폼. 본문 폼과 형제여야 한다(머리말 참고). */
                xtype: 'form',
                itemId: 'fileForm',
                border: false,
                hidden: true,
                bodyStyle: 'background:transparent',
                layout: { type: 'hbox', align: 'stretch' },
                items: [
                    {
                        xtype: 'combobox',
                        itemId: 'fileTypeCd',
                        name: 'V_TYPE_CD_SEL',
                        fieldLabel: '구분',
                        labelWidth: 40,
                        width: 170,
                        editable: false,
                        value: 'MSDS',
                        displayField: 'DTL_NM',
                        valueField: 'DTL_CD',
                        store: HubUtil.codeStore('PROP_FILE', false)
                    },
                    {
                        xtype: 'filefield',
                        itemId: 'fileInput',
                        name: 'HUB_FILE',
                        margin: '0 0 0 8',
                        flex: 1,
                        buttonText: '파일선택',
                        hideLabel: true
                    },
                    {
                        xtype: 'button',
                        margin: '0 0 0 8',
                        width: 90,
                        text: '첨부등록',
                        handler: function (b) { b.up('hubnpfilepanel').doUpload(); }
                    }
                ]
            });
        }

        items.push({
            xtype: 'grid',
            itemId: 'fileGrid',
            cls: 'hub-grid',
            margin: '8 0 0 0',
            height: me.gridHeight,
            store: me.fileStore,
            header: false,
            columnLines: true,
            viewConfig: {
                emptyText: '<div style="padding:18px;text-align:center;color:#74819a">첨부된 서류가 없습니다.</div>',
                deferEmptyText: false
            },
            listeners: {
                itemdblclick: function (view, rec) { view.up('hubnpfilepanel').doDownload(rec); }
            },
            columns: [
                { dataIndex: 'TYPE_NM', text: '구분', width: 80, align: 'center' },
                { dataIndex: 'FILE_NAME', text: '파일명', flex: 1, minWidth: 220 },
                {
                    dataIndex: 'FILE_SIZE', text: '크기', width: 90, align: 'right',
                    renderer: function (v) { return v ? Ext.util.Format.fileSize(v) : ''; }
                },
                { dataIndex: 'INSRT_DT', text: '등록일시', width: 130, align: 'center' },
                {
                    xtype: 'actioncolumn', text: '다운', width: 50, align: 'center',
                    items: [{
                        glyph: 'xf019@FontAwesome',
                        tooltip: '다운로드',
                        handler: function (view, ri, ci, item, e, rec) {
                            view.up('hubnpfilepanel').doDownload(rec);
                        }
                    }]
                },
                {
                    xtype: 'actioncolumn', itemId: 'fileDelCol', text: '삭제', width: 50, align: 'center',
                    hidden: true,
                    items: [{
                        glyph: 'xf00d@FontAwesome',
                        tooltip: '삭제',
                        handler: function (view, ri, ci, item, e, rec) {
                            view.up('hubnpfilepanel').doDelete(rec);
                        }
                    }]
                }
            ]
        });

        me.items = items;
        me.callParent(arguments);
    },

    afterRender: function () {
        this.callParent(arguments);
        this.refreshUi();
        this.loadFiles();
    },

    onDestroy: function () {
        Ext.destroy(this.fileStore);
        this.callParent(arguments);
    },

    /* config setter 후크. 값이 바뀌면 화면/목록을 맞춘다. */
    updateNpNo: function () {
        if (this.rendered) {
            this.refreshUi();
            this.loadFiles();
        }
    },

    updateEditable: function () {
        if (this.rendered) { this.refreshUi(); }
    },

    /* 등록/삭제 경로와 안내 문구를 현재 상태에 맞춘다. */
    refreshUi: function () {
        var me = this;
        var canEdit = !!(me.allowUpload && me.getEditable() && me.getNpNo());
        var fform = me.down('#fileForm');
        var delCol = me.down('#fileDelCol');
        var hint = me.down('#fileHint');

        if (fform) { fform.setVisible(canEdit); }
        if (delCol) { delCol.setVisible(canEdit); }

        if (!hint) { return; }
        if (canEdit) {
            hint.setHtml('MSDS / TDS / COA 등을 등록하세요. 제출 후에는 첨부를 변경할 수 없습니다. ' +
                '(허용: pdf, doc(x), xls(x), ppt(x), 이미지, zip, hwp / 최대 30MB)');
        } else if (!me.getNpNo()) {
            hint.setHtml('제안을 먼저 저장하면 첨부를 등록할 수 있습니다.');
        } else if (me.allowUpload) {
            hint.setHtml('제출된 제안은 첨부를 변경할 수 없습니다. 다운로드만 가능합니다.');
        } else {
            hint.setHtml('공급사가 제출한 서류입니다. 다운로드 아이콘 또는 더블클릭으로 내려받습니다.');
        }
    },

    loadFiles: function () {
        var me = this;
        var store = me.fileStore;

        if (!me.getNpNo()) {
            store.removeAll();
            return;
        }

        store.load({
            params: { V_NP_NO: me.getNpNo() },
            callback: function (recs, op, success) {
                HubUtil.afterLoad(store, success, op);
            }
        });
    },

    doUpload: function () {
        var me = this;

        if (!me.getNpNo()) {
            Ext.Msg.alert('확인', '제안을 먼저 저장하세요.');
            return;
        }

        var input = me.down('#fileInput');
        var typeCd = me.down('#fileTypeCd').getValue();

        if (!input.getValue()) {
            Ext.Msg.alert('확인', '파일을 선택하세요.');
            return;
        }
        if (!typeCd) {
            Ext.Msg.alert('확인', '첨부 구분을 선택하세요.');
            return;
        }

        me.down('#fileForm').getForm().submit({
            url: Hub.NpFilePanel.URL,
            params: {
                V_TYPE: 'I',
                V_NP_NO: me.getNpNo(),
                V_TYPE_CD: typeCd
            },
            waitMsg: '업로드 중...',
            success: function (f, action) {
                HubUtil.toast((action.result && action.result.message) || '첨부가 등록되었습니다.');
                input.reset();
                me.loadFiles();
                me.fireEvent('filechange', me);
            },
            failure: function (f, action) {
                var res = action.result || {};
                if (res.code === 'NO_SESSION') {
                    Ext.Msg.alert('세션 만료', res.message || '다시 로그인해 주세요.', function () {
                        parent.window.location = '/index.jsp';
                    });
                    return;
                }
                Ext.Msg.alert('확인', res.message || '업로드에 실패했습니다.');
            }
        });
    },

    doDownload: function (fileRec) {
        var url = Hub.NpFilePanel.URL +
            '?V_TYPE=DOWN' +
            '&V_NP_NO=' + encodeURIComponent(this.getNpNo()) +
            '&V_TYPE_CD=' + encodeURIComponent(fileRec.get('TYPE_CD')) +
            '&V_SEQ=' + encodeURIComponent(fileRec.get('SEQ'));

        /* 첨부 응답이므로 화면은 그대로 있고 다운로드만 시작된다. */
        window.location.href = url;
    },

    doDelete: function (fileRec) {
        var me = this;

        HubUtil.action({
            url: Hub.NpFilePanel.URL,
            confirm: '[' + Ext.String.htmlEncode(fileRec.get('FILE_NAME')) + '] 을(를) 삭제하시겠습니까?',
            mask: me.up('window') || me,
            params: {
                V_TYPE: 'D',
                V_NP_NO: me.getNpNo(),
                V_TYPE_CD: fileRec.get('TYPE_CD'),
                V_SEQ: fileRec.get('SEQ')
            },
            success: function () {
                me.loadFiles();
                me.fireEvent('filechange', me);
            }
        });
    }
});
