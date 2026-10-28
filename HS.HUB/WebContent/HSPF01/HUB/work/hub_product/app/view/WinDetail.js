/*
 * 제품제안 등록/수정/조회 팝업 (첨부 포함)
 *
 *   첨부는 제안번호가 있어야 붙일 수 있으므로 신규 저장 전에는 잠가둔다.
 *   서버도 작성중(TMP) 상태만 첨부 변경을 허용한다 - 제출 후 평가 근거가
 *   바뀌면 안 되기 때문이다.
 *
 *   [구조 주의]
 *     본문 폼(mainForm)과 업로드 폼(fileForm)을 형제로 둔다.
 *     Ext.form.Panel 은 실제 <form> 을 렌더링하므로 폼 안에 폼을 넣으면
 *     브라우저 파서가 안쪽 <form> 을 제거해 파일 업로드가 동작하지 않는다.
 */
Ext.define('HUB_PRODUCT.view.WinDetail', {
    extend: 'Ext.window.Window',
    alias: 'widget.windetail',

    requires: [
        'Ext.container.Container',
        'Ext.form.Panel',
        'Ext.form.FieldSet',
        'Ext.form.FieldContainer',
        'Ext.form.field.Text',
        'Ext.form.field.TextArea',
        'Ext.form.field.Number',
        'Ext.form.field.ComboBox',
        'Ext.form.field.Display',
        'Ext.form.field.File',
        'Ext.grid.Panel',
        'Ext.grid.column.Action'
    ],

    cls: 'hub-win',
    title: '제품 제안',
    modal: true,
    width: 900,
    height: 720,
    layout: 'fit',
    closeAction: 'destroy',

    config: {
        /* 'I' 신규 / 'U' 수정 / 'V' 조회 */
        mode: 'I',
        record: null
    },

    /* 신규 저장 후 부여된 제안번호를 보관한다. */
    curPropNo: '',

    initComponent: function () {
        var me = this;

        me.items = [{
            xtype: 'container',
            scrollable: true,
            layout: { type: 'vbox', align: 'stretch' },
            padding: 14,
            items: [

                /* ── 본문 폼 ─────────────────────────────────────────── */
                {
                    xtype: 'form',
                    itemId: 'mainForm',
                    border: false,
                    bodyStyle: 'background:transparent',
                    layout: { type: 'vbox', align: 'stretch' },
                    defaults: { labelWidth: 90, msgTarget: 'side' },
                    items: [
                        {
                            xtype: 'fieldset',
                            title: '제안 기본정보',
                            layout: { type: 'vbox', align: 'stretch' },
                            items: [
                                {
                                    xtype: 'fieldcontainer',
                                    layout: { type: 'hbox', align: 'stretch' },
                                    items: [
                                        {
                                            xtype: 'displayfield',
                                            name: 'PROP_NO_DISP',
                                            fieldLabel: '제안번호',
                                            labelWidth: 90,
                                            width: 300,
                                            value: '(저장 시 자동 부여)'
                                        },
                                        {
                                            xtype: 'displayfield',
                                            name: 'STAT_DISP',
                                            fieldLabel: '상태',
                                            labelWidth: 60,
                                            flex: 1,
                                            value: HubUtil.badge('작성중', 'b-normal')
                                        }
                                    ]
                                },
                                {
                                    xtype: 'combobox',
                                    name: 'SRC_NO',
                                    itemId: 'srcCombo',
                                    fieldLabel: '연관 소싱건',
                                    editable: false,
                                    queryMode: 'local',
                                    displayField: 'DTL_NM',
                                    valueField: 'DTL_CD',
                                    store: 'SrcStore',
                                    emptyText: '소개요청 받은 소싱건 (자발적 제안이면 비워둡니다)',
                                    listConfig: {
                                        itemTpl: [
                                            '<div><b>{DTL_NM}</b></div>',
                                            '<div style="font-size:11px;color:#74819a">',
                                            '품목 {ITEM_NM} / 회신기한 {DUE_DT}',
                                            '</div>'
                                        ]
                                    },
                                    listeners: {
                                        select: function (cb, rec) {
                                            cb.up('window').showSrcSpec(rec);
                                        }
                                    }
                                },
                                {
                                    xtype: 'displayfield',
                                    itemId: 'srcSpec',
                                    fieldLabel: '요구사양',
                                    hidden: true,
                                    cls: 'hub-readonly'
                                },
                                {
                                    xtype: 'textfield',
                                    name: 'PROD_NM',
                                    fieldLabel: '제품명',
                                    cls: 'hub-required',
                                    allowBlank: false,
                                    maxLength: 200,
                                    enforceMaxLength: true
                                },
                                {
                                    xtype: 'fieldcontainer',
                                    layout: { type: 'hbox', align: 'stretch' },
                                    items: [
                                        {
                                            xtype: 'textfield',
                                            name: 'MAKER',
                                            fieldLabel: '제조사',
                                            labelWidth: 90,
                                            width: 300,
                                            maxLength: 100,
                                            enforceMaxLength: true
                                        },
                                        {
                                            xtype: 'textfield',
                                            name: 'ORIGIN',
                                            fieldLabel: '원산지',
                                            labelWidth: 60,
                                            width: 220,
                                            maxLength: 50,
                                            enforceMaxLength: true
                                        },
                                        {
                                            xtype: 'textfield',
                                            name: 'MODEL_NO',
                                            fieldLabel: '모델/규격',
                                            labelWidth: 75,
                                            flex: 1,
                                            maxLength: 100,
                                            enforceMaxLength: true
                                        }
                                    ]
                                }
                            ]
                        },
                        {
                            xtype: 'fieldset',
                            title: '거래 조건',
                            layout: { type: 'vbox', align: 'stretch' },
                            items: [
                                {
                                    xtype: 'fieldcontainer',
                                    layout: { type: 'hbox', align: 'stretch' },
                                    items: [
                                        {
                                            xtype: 'numberfield',
                                            name: 'UNIT_PRC',
                                            fieldLabel: '단가',
                                            labelWidth: 90,
                                            width: 240,
                                            minValue: 0,
                                            decimalPrecision: 4,
                                            hideTrigger: true,
                                            keyNavEnabled: false,
                                            mouseWheelEnabled: false
                                        },
                                        {
                                            xtype: 'textfield',
                                            name: 'CURR_CD',
                                            fieldLabel: '통화',
                                            labelWidth: 50,
                                            width: 130,
                                            maxLength: 5,
                                            enforceMaxLength: true,
                                            emptyText: 'KRW'
                                        },
                                        {
                                            xtype: 'numberfield',
                                            name: 'MOQ',
                                            fieldLabel: 'MOQ',
                                            labelWidth: 55,
                                            width: 200,
                                            margin: '0 0 0 20',
                                            minValue: 0,
                                            decimalPrecision: 4,
                                            hideTrigger: true,
                                            keyNavEnabled: false,
                                            mouseWheelEnabled: false
                                        },
                                        {
                                            xtype: 'textfield',
                                            name: 'UOM',
                                            fieldLabel: '단위',
                                            labelWidth: 45,
                                            flex: 1,
                                            maxLength: 10,
                                            enforceMaxLength: true
                                        }
                                    ]
                                },
                                {
                                    xtype: 'numberfield',
                                    name: 'LEAD_TIME',
                                    fieldLabel: '리드타임(일)',
                                    width: 240,
                                    minValue: 0,
                                    allowDecimals: false,
                                    hideTrigger: true,
                                    keyNavEnabled: false,
                                    mouseWheelEnabled: false
                                }
                            ]
                        },
                        {
                            xtype: 'fieldset',
                            title: '제안 내용',
                            layout: { type: 'vbox', align: 'stretch' },
                            items: [
                                {
                                    xtype: 'textarea',
                                    name: 'PROP_DESC',
                                    fieldLabel: '제안내용',
                                    height: 110,
                                    maxLength: 2000,
                                    enforceMaxLength: true,
                                    emptyText: '기존 대비 개선점, 적용 실적, 인증 보유 현황 등'
                                }
                            ]
                        }
                    ]
                },

                /* ── 첨부 (본문 폼 밖) ───────────────────────────────── */
                {
                    xtype: 'fieldset',
                    itemId: 'fileSet',
                    title: '첨부서류 (MSDS / TDS / COA)',
                    layout: { type: 'vbox', align: 'stretch' },
                    items: [
                        {
                            xtype: 'component',
                            itemId: 'fileHint',
                            style: 'font-size:12px;color:#74819a;padding:2px 0 8px 0',
                            html: '제안을 먼저 저장하면 첨부를 등록할 수 있습니다.'
                        },
                        {
                            /* 업로드 전용 폼. mainForm 과 형제여야 한다. */
                            xtype: 'form',
                            itemId: 'fileForm',
                            border: false,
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
                                    itemId: 'fileAddBtn',
                                    margin: '0 0 0 8',
                                    width: 90,
                                    text: '첨부등록',
                                    handler: function (b) { b.up('window').doUpload(); }
                                }
                            ]
                        },
                        {
                            xtype: 'grid',
                            itemId: 'fileGrid',
                            cls: 'hub-grid',
                            margin: '8 0 0 0',
                            height: 170,
                            store: 'FileStore',
                            header: false,
                            columnLines: true,
                            viewConfig: {
                                emptyText: '<div style="padding:18px;text-align:center;color:#74819a">첨부된 서류가 없습니다.</div>',
                                deferEmptyText: false
                            },
                            columns: [
                                { dataIndex: 'TYPE_NM', text: '구분', width: 80, align: 'center' },
                                { dataIndex: 'FILE_NAME', text: '파일명', flex: 1, minWidth: 220 },
                                {
                                    dataIndex: 'FILE_SIZE', text: '크기', width: 90, align: 'right',
                                    renderer: function (v) {
                                        return v ? Ext.util.Format.fileSize(v) : '';
                                    }
                                },
                                { dataIndex: 'INSRT_DT', text: '등록일시', width: 130, align: 'center' },
                                {
                                    xtype: 'actioncolumn', text: '다운', width: 50, align: 'center',
                                    items: [{
                                        glyph: 'xf019@FontAwesome',
                                        tooltip: '다운로드',
                                        handler: function (view, ri, ci, item, e, rec) {
                                            view.up('window').doDownload(rec);
                                        }
                                    }]
                                },
                                {
                                    xtype: 'actioncolumn', itemId: 'fileDelCol', text: '삭제', width: 50, align: 'center',
                                    items: [{
                                        glyph: 'xf00d@FontAwesome',
                                        tooltip: '삭제',
                                        handler: function (view, ri, ci, item, e, rec) {
                                            view.up('window').doFileDelete(rec);
                                        }
                                    }]
                                }
                            ]
                        }
                    ]
                },

                /* ── 평가 결과 (읽기전용) ────────────────────────────── */
                {
                    xtype: 'fieldset',
                    itemId: 'evalSet',
                    title: '평가 결과',
                    hidden: true,
                    layout: { type: 'vbox', align: 'stretch' },
                    defaults: { labelWidth: 90 },
                    items: [
                        { xtype: 'displayfield', itemId: 'evalInfo',    fieldLabel: '평가자' },
                        { xtype: 'displayfield', itemId: 'evalComment', fieldLabel: '평가의견' }
                    ]
                }
            ]
        }];

        me.buttons = [
            {
                text: '저장',
                itemId: 'winSaveBtn',
                width: 100,
                cls: 'hub-btn-primary',
                handler: function (b) { b.up('window').doSave(false); }
            },
            {
                text: '저장 후 제출',
                itemId: 'winSaveSubmitBtn',
                width: 130,
                cls: 'hub-btn-ok',
                handler: function (b) { b.up('window').doSave(true); }
            },
            {
                text: '닫기',
                width: 90,
                handler: function (b) { b.up('window').close(); }
            }
        ];

        me.callParent(arguments);
    },

    afterRender: function () {
        var me = this;
        me.callParent(arguments);

        var form = me.down('#mainForm');
        var rec = me.getRecord();
        var mode = me.getMode();

        /* 소싱건 콤보는 공급사 본인이 소개요청 받은 건만 내려온다. */
        var srcStore = Ext.getStore('SrcStore');
        srcStore.load({
            callback: function (recs, op, success) {
                HubUtil.afterLoad(srcStore, success, op);
                if (rec && rec.get('SRC_NO')) {
                    me.down('#srcCombo').setValue(rec.get('SRC_NO'));
                    me.showSrcSpec(srcStore.findRecord('DTL_CD', rec.get('SRC_NO')));
                }
            }
        });

        if (mode === 'I' || !rec) {
            me.setTitle('제품 제안 신규등록');
            me.setFileSectionEnabled(false, false);
            form.down('[name=PROD_NM]').focus(false, 200);
            return;
        }

        me.curPropNo = rec.get('PROP_NO');
        me.setTitle((mode === 'V' ? '제품 제안 조회 - ' : '제품 제안 수정 - ') + me.curPropNo);

        var enc = Ext.String.htmlEncode;
        form.getForm().setValues({
            PROP_NO_DISP: me.curPropNo,
            STAT_DISP: HubUtil.badge(rec.get('STAT_NM'), rec.get('STAT_CLS')),
            PROD_NM: rec.get('PROD_NM'),
            MAKER: rec.get('MAKER'),
            ORIGIN: rec.get('ORIGIN'),
            MODEL_NO: rec.get('MODEL_NO'),
            UNIT_PRC: rec.get('UNIT_PRC'),
            CURR_CD: rec.get('CURR_CD'),
            MOQ: rec.get('MOQ'),
            UOM: rec.get('UOM'),
            LEAD_TIME: rec.get('LEAD_TIME'),
            PROP_DESC: rec.get('PROP_DESC')
        });

        /* 평가 결과는 폼 밖이라 setValues 로 닿지 않는다. 직접 넣는다. */
        if (rec.get('EVAL_DT')) {
            me.down('#evalInfo').setValue(
                enc((rec.get('EVAL_USR_NM') || '') + ' ' + (rec.get('EVAL_DT') || '')));
            me.down('#evalComment').setValue(
                enc(rec.get('EVAL_COMMENT') || '').replace(/\n/g, '<br>'));
            me.down('#evalSet').show();
        }

        /* 작성중(TMP)만 편집/첨부 가능. 그 외는 조회로 고정한다. */
        var editable = (mode !== 'V') && (rec.get('STAT_CD') === 'TMP');
        me.setFileSectionEnabled(editable, true);
        me.loadFiles();

        if (!editable) {
            Ext.each([me.down('#winSaveBtn'), me.down('#winSaveSubmitBtn')], function (b) {
                if (b) { b.hide(); }
            });
            form.getForm().getFields().each(function (f) {
                f.setReadOnly(true);
                f.addCls('hub-readonly');
            });
        }
    },

    showSrcSpec: function (srcRec) {
        var d = this.down('#srcSpec');
        if (!srcRec) { d.hide(); return; }

        var enc = Ext.String.htmlEncode;
        var html = enc(srcRec.get('SPEC_DESC') || '요구사양이 등록되지 않았습니다.')
                        .replace(/\n/g, '<br>');

        /* 구매팀이 소개요청 때 남긴 메모를 같이 보여준다. 요청 의도가 여기 담긴다. */
        var memo = srcRec.get('INTRO_REMARK');
        if (memo) {
            html += '<div style="margin-top:6px;padding:6px 8px;background:#f6f8fb;' +
                    'border-left:3px solid #1f5aa8;font-size:12px;color:#5b6880">' +
                    '<b>구매팀 요청메모</b><br>' + enc(memo).replace(/\n/g, '<br>') +
                    '</div>';
        }

        d.setValue(html);
        d.show();
    },

    /*
     * 첨부 영역 활성화
     *   canEdit=false 이면 등록/삭제 경로를 없앤다.
     *   hasNo=true 면 제안번호가 있어 목록 조회/다운로드는 가능하다.
     */
    setFileSectionEnabled: function (canEdit, hasNo) {
        var me = this;
        var fform = me.down('#fileForm');
        var hint = me.down('#fileHint');
        var grid = me.down('#fileGrid');
        var delCol = grid ? grid.down('#fileDelCol') : null;

        if (fform) { fform.setVisible(!!canEdit); }
        if (delCol) { delCol.setVisible(!!canEdit); }

        if (hint) {
            if (canEdit) {
                hint.setHtml('MSDS / TDS / COA 등을 등록하세요. 제출 후에는 첨부를 변경할 수 없습니다. ' +
                    '(허용: pdf, doc(x), xls(x), ppt(x), 이미지, zip, hwp / 최대 30MB)');
            } else if (hasNo) {
                hint.setHtml('제출된 제안은 첨부를 변경할 수 없습니다. 다운로드만 가능합니다.');
            } else {
                hint.setHtml('제안을 먼저 저장하면 첨부를 등록할 수 있습니다.');
            }
        }
    },

    onSaved: Ext.emptyFn,

    loadFiles: function () {
        var me = this;
        if (!me.curPropNo) { return; }

        var store = Ext.getStore('FileStore');
        store.load({
            params: { V_PROP_NO: me.curPropNo },
            callback: function (recs, op, success) {
                HubUtil.afterLoad(store, success, op);
            }
        });
    },

    doSave: function (submitAfter) {
        var me = this;
        var form = me.down('#mainForm');

        if (!form.isValid()) {
            Ext.Msg.alert('확인', '필수 항목을 입력해 주세요.');
            return;
        }

        var v = form.getForm().getValues();
        var isNew = !me.curPropNo;
        var rec = me.getRecord();

        var numStr = function (x) {
            return (x === null || x === undefined || x === '') ? '' : String(x);
        };

        var params = {
            V_TYPE: isNew ? 'I' : 'U',
            V_SRC_NO: me.down('#srcCombo').getValue() || '',
            V_PROD_NM: v.PROD_NM || '',
            V_MAKER: v.MAKER || '',
            V_ORIGIN: v.ORIGIN || '',
            V_MODEL_NO: v.MODEL_NO || '',
            V_UNIT_PRC: numStr(v.UNIT_PRC),
            V_CURR_CD: v.CURR_CD || '',
            V_MOQ: numStr(v.MOQ),
            V_UOM: v.UOM || '',
            V_LEAD_TIME: numStr(v.LEAD_TIME),
            V_PROP_DESC: v.PROP_DESC || ''
        };

        if (!isNew) {
            params.V_PROP_NO = me.curPropNo;
            params.V_VER_TOKEN = rec ? rec.get('VER_TOKEN') : '';
        }

        HubUtil.action({
            url: 'sql/HUB_PRODUCT.jsp',
            params: params,
            mask: me,
            successMsg: false,
            success: function (res) {
                if (isNew) {
                    me.curPropNo = res.outNo;
                    form.getForm().setValues({ PROP_NO_DISP: me.curPropNo });
                    me.setTitle('제품 제안 수정 - ' + me.curPropNo);
                    me.setFileSectionEnabled(true, true);
                    /*
                     * 신규가 수정으로 바뀌었다. 이후 저장은 U 로 나가야 하는데
                     * 낙관적 락 토큰은 아직 없다. 다음 저장에서 토큰 없이 보내면
                     * 프로시저가 검사를 생략하므로 그대로 동작한다.
                     */
                }

                if (!submitAfter) {
                    HubUtil.toast(res.message || '저장되었습니다.');
                    me.onSaved();
                    // 첨부를 이어서 등록할 수 있게 창을 닫지 않는다.
                    return;
                }

                me.doSubmit();
            }
        });
    },

    doSubmit: function () {
        var me = this;
        if (!me.curPropNo) { return; }

        HubUtil.action({
            url: 'sql/HUB_PRODUCT.jsp',
            confirm: '제안을 제출하시겠습니까?<br>' +
                     '<span style="color:#74819a">제출 후에는 내용과 첨부를 변경할 수 없습니다.</span>',
            mask: me,
            params: { V_TYPE: 'SUBMIT', V_PROP_NO: me.curPropNo },
            success: function () {
                me.onSaved();
                me.close();
            }
        });
    },

    doUpload: function () {
        var me = this;

        if (!me.curPropNo) {
            Ext.Msg.alert('확인', '제안을 먼저 저장하세요.');
            return;
        }

        var fform = me.down('#fileForm');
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

        fform.getForm().submit({
            url: 'sql/HUB_PRODUCT_FILE.jsp',
            params: {
                V_TYPE: 'I',
                V_PROP_NO: me.curPropNo,
                V_TYPE_CD: typeCd
            },
            waitMsg: '업로드 중...',
            success: function (f, action) {
                HubUtil.toast((action.result && action.result.message) || '첨부가 등록되었습니다.');
                input.reset();
                me.loadFiles();
                me.onSaved();
            },
            failure: function (f, action) {
                var msg = (action.result && action.result.message) || '업로드에 실패했습니다.';
                Ext.Msg.alert('확인', msg);
            }
        });
    },

    doDownload: function (fileRec) {
        var me = this;
        var url = 'sql/HUB_PRODUCT_FILE.jsp' +
            '?V_TYPE=DOWN' +
            '&V_PROP_NO=' + encodeURIComponent(me.curPropNo) +
            '&V_TYPE_CD=' + encodeURIComponent(fileRec.get('TYPE_CD')) +
            '&V_SEQ=' + encodeURIComponent(fileRec.get('SEQ'));

        /* 첨부 응답이므로 화면은 그대로 있고 다운로드만 시작된다. */
        window.location.href = url;
    },

    doFileDelete: function (fileRec) {
        var me = this;

        HubUtil.action({
            url: 'sql/HUB_PRODUCT_FILE.jsp',
            confirm: '[' + Ext.String.htmlEncode(fileRec.get('FILE_NAME')) + '] 을(를) 삭제하시겠습니까?',
            mask: me,
            params: {
                V_TYPE: 'D',
                V_PROP_NO: me.curPropNo,
                V_TYPE_CD: fileRec.get('TYPE_CD'),
                V_SEQ: fileRec.get('SEQ')
            },
            success: function () {
                me.loadFiles();
                me.onSaved();
            }
        });
    }
});
