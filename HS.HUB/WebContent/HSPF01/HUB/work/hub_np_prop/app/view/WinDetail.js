/*
 * 신규 제품 제안 작성/수정 팝업 (첨부 MSDS / TDS / COA 포함)
 *
 *   id 대신 name + form.getValues() 를 쓴다(소싱 요청 WinDetail 과 같은 이유).
 *   저장 로직을 창 안에 두어 화면 어디서 열어도 같은 규칙으로 동작하게 한다.
 *
 *   [첨부]  소싱 현황(hub_product) WinDetail 과 같은 규칙
 *     첨부는 제안번호가 있어야 붙일 수 있으므로 신규 저장 전에는 잠가둔다.
 *     그래서 [저장] 은 창을 닫지 않는다. 저장 후 이어서 첨부를 등록한다.
 *     서버도 작성중/미접수 상태만 첨부 변경을 허용한다.
 *
 *   [구조 주의]
 *     본문 폼(mainForm)과 첨부 패널(업로드 폼 포함)을 형제로 둔다.
 *     폼 안에 폼을 넣으면 브라우저가 안쪽 <form> 을 제거해 업로드가 동작하지 않는다.
 */
Ext.define('HUB_NP_PROP.view.WinDetail', {
    extend: 'Ext.window.Window',
    alias: 'widget.windetail',

    requires: [
        'Hub.NpFilePanel',
        'Ext.container.Container',
        'Ext.form.Panel',
        'Ext.form.FieldSet',
        'Ext.form.FieldContainer',
        'Ext.form.field.Text',
        'Ext.form.field.TextArea',
        'Ext.form.field.Number',
        'Ext.form.field.ComboBox',
        'Ext.form.field.Display'
    ],

    cls: 'hub-win',
    title: '신규 제품 제안',
    modal: true,
    width: 880,
    minWidth: 680,
    height: 760,
    layout: 'fit',
    closeAction: 'destroy',

    config: {
        /* 'I' 신규 / 'U' 수정 / 'V' 조회전용 */
        mode: 'I',
        record: null
    },

    /* 신규 저장 후 부여된 제안번호 / 다음 저장에 보낼 낙관적 락 토큰 */
    curNpNo: '',
    verToken: '',

    initComponent: function () {
        var me = this;

        var numCfg = {
            xtype: 'numberfield',
            minValue: 0,
            hideTrigger: true,
            keyNavEnabled: false,
            mouseWheelEnabled: false
        };

        me.items = [{
            xtype: 'container',
            scrollable: true,
            padding: 14,
            layout: { type: 'vbox', align: 'stretch' },
            items: [{
            /* ── 본문 폼 ── */
            xtype: 'form',
            itemId: 'mainForm',
            border: false,
            bodyStyle: 'background:transparent',
            layout: { type: 'vbox', align: 'stretch' },
            defaults: { labelWidth: 90, msgTarget: 'side' },
            items: [
                {
                    xtype: 'fieldset',
                    title: '기본정보',
                    layout: { type: 'vbox', align: 'stretch' },
                    items: [
                        {
                            xtype: 'fieldcontainer',
                            layout: { type: 'hbox', align: 'stretch' },
                            items: [
                                {
                                    xtype: 'displayfield',
                                    name: 'NP_NO_DISP',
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
                            xtype: 'textfield',
                            name: 'PROD_NM',
                            fieldLabel: '제품명',
                            cls: 'hub-required',
                            allowBlank: false,
                            maxLength: 200,
                            enforceMaxLength: true,
                            emptyText: '제안하려는 신규 제품명을 적어주세요'
                        },
                        {
                            // fieldset 이 vbox stretch 라 콤보 폭을 유지하려고 감싼다.
                            xtype: 'fieldcontainer',
                            layout: { type: 'hbox', align: 'stretch' },
                            items: [
                                {
                                    xtype: 'combobox',
                                    name: 'CAT_CD',
                                    fieldLabel: '품목그룹',
                                    labelWidth: 90,
                                    width: 300,
                                    editable: false,
                                    displayField: 'DTL_NM',
                                    valueField: 'DTL_CD',
                                    store: HubUtil.codeStore('SRC_CAT', false)
                                }
                            ]
                        }
                    ]
                },
                {
                    xtype: 'fieldset',
                    title: '제품 사양 / 거래조건',
                    layout: { type: 'vbox', align: 'stretch' },
                    items: [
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
                                    labelWidth: 70,
                                    flex: 1,
                                    margin: '0 0 0 10',
                                    maxLength: 100,
                                    enforceMaxLength: true
                                }
                            ]
                        },
                        {
                            xtype: 'fieldcontainer',
                            layout: { type: 'hbox', align: 'stretch' },
                            items: [
                                Ext.apply({
                                    name: 'UNIT_PRC',
                                    fieldLabel: '단가',
                                    labelWidth: 90,
                                    width: 240,
                                    decimalPrecision: 4
                                }, numCfg),
                                {
                                    xtype: 'textfield',
                                    name: 'CURR_CD',
                                    fieldLabel: '통화',
                                    labelWidth: 40,
                                    width: 120,
                                    margin: '0 0 0 10',
                                    maxLength: 5,
                                    enforceMaxLength: true,
                                    emptyText: 'KRW'
                                },
                                Ext.apply({
                                    name: 'MOQ',
                                    fieldLabel: 'MOQ',
                                    labelWidth: 40,
                                    width: 170,
                                    margin: '0 0 0 20',
                                    decimalPrecision: 4
                                }, numCfg),
                                {
                                    xtype: 'textfield',
                                    name: 'UOM',
                                    fieldLabel: '단위',
                                    labelWidth: 40,
                                    flex: 1,
                                    margin: '0 0 0 10',
                                    maxLength: 10,
                                    enforceMaxLength: true
                                }
                            ]
                        },
                        {
                            xtype: 'fieldcontainer',
                            layout: { type: 'hbox', align: 'stretch' },
                            items: [
                                Ext.apply({
                                    name: 'LEAD_TIME',
                                    fieldLabel: '리드타임(일)',
                                    labelWidth: 90,
                                    width: 240,
                                    allowDecimals: false
                                }, numCfg)
                            ]
                        }
                    ]
                },
                {
                    xtype: 'fieldset',
                    title: '제품 설명 / 적용 제안',
                    layout: { type: 'vbox', align: 'stretch' },
                    items: [
                        {
                            xtype: 'textarea',
                            name: 'PROD_DESC',
                            fieldLabel: '제품설명',
                            height: 110,
                            maxLength: 2000,
                            enforceMaxLength: true,
                            emptyText: '특징, 성능, 인증, 기존 제품 대비 장점 등'
                        },
                        {
                            xtype: 'textarea',
                            name: 'APPLY_DESC',
                            fieldLabel: '적용제안',
                            height: 70,
                            maxLength: 1000,
                            enforceMaxLength: true,
                            emptyText: '어느 공정 / 제품에 적용하면 좋은지'
                        },
                        {
                            xtype: 'textarea',
                            name: 'REMARK',
                            fieldLabel: '비고',
                            height: 60,
                            maxLength: 1000,
                            enforceMaxLength: true
                        }
                    ]
                },
                {
                    /* 구매팀 / 기술팀 판단 의견. 판단이 있을 때만 보인다. */
                    xtype: 'fieldset',
                    itemId: 'apprSet',
                    title: '처리 의견',
                    hidden: true,
                    layout: { type: 'vbox', align: 'stretch' },
                    items: [
                        {
                            xtype: 'textarea',
                            name: 'RCV_COMMENT',
                            itemId: 'rcvComment',
                            fieldLabel: '구매팀 의견',
                            cls: 'hub-readonly',
                            readOnly: true,
                            hidden: true,
                            height: 60
                        },
                        {
                            xtype: 'textarea',
                            name: 'TECH_COMMENT',
                            itemId: 'techComment',
                            fieldLabel: '기술팀 의견',
                            cls: 'hub-readonly',
                            readOnly: true,
                            hidden: true,
                            height: 60
                        }
                    ]
                }
            ]
            }, {
                /* ── 첨부 (본문 폼 밖, 형제 위치) ── */
                xtype: 'hubnpfilepanel',
                itemId: 'filePanel',
                allowUpload: true,
                listeners: {
                    // 목록의 첨부서류 ☑ 표시를 갱신한다.
                    filechange: function (p) { p.up('window').onSaved(); }
                }
            }]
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

    /* 팝업이 열릴 때 레코드를 채운다. */
    afterRender: function () {
        var me = this;
        me.callParent(arguments);

        var form = me.down('#mainForm');
        var filePanel = me.down('#filePanel');
        var rec = me.getRecord();
        var mode = me.getMode();

        if (mode === 'I' || !rec) {
            me.setTitle('신규 제품 제안 작성');
            filePanel.setEditable(true);    // 제안번호가 없으므로 실제로는 '먼저 저장' 안내만 보인다
            form.down('[name=PROD_NM]').focus(false, 200);
            return;
        }

        me.curNpNo = rec.get('NP_NO');
        me.verToken = rec.get('VER_TOKEN');
        me.setTitle((mode === 'V' ? '신규 제품 제안 조회 - ' : '신규 제품 제안 수정 - ') + me.curNpNo);

        form.getForm().setValues({
            NP_NO_DISP: me.curNpNo,
            STAT_DISP: HubUtil.badge(rec.get('STAT_NM'), rec.get('STAT_CLS')),
            PROD_NM: rec.get('PROD_NM'),
            CAT_CD: rec.get('CAT_CD'),
            MAKER: rec.get('MAKER'),
            ORIGIN: rec.get('ORIGIN'),
            MODEL_NO: rec.get('MODEL_NO'),
            UNIT_PRC: rec.get('UNIT_PRC'),
            CURR_CD: rec.get('CURR_CD'),
            MOQ: rec.get('MOQ'),
            UOM: rec.get('UOM'),
            LEAD_TIME: rec.get('LEAD_TIME'),
            PROD_DESC: rec.get('PROD_DESC'),
            APPLY_DESC: rec.get('APPLY_DESC'),
            REMARK: rec.get('REMARK'),
            RCV_COMMENT: rec.get('RCV_COMMENT'),
            TECH_COMMENT: rec.get('TECH_COMMENT')
        });

        // 미접수 사유 / 기술팀 의견이 있으면 보여준다. 미접수 건은 이걸 보고 보완한다.
        var hasRcv = !!rec.get('RCV_COMMENT');
        var hasTech = !!rec.get('TECH_COMMENT');
        if (hasRcv || hasTech) {
            form.down('#apprSet').show();
            if (hasRcv) { form.down('#rcvComment').show(); }
            if (hasTech) { form.down('#techComment').show(); }
        }

        // 작성중/미접수(EDITABLE_YN)만 본문과 첨부를 바꿀 수 있다. 그 외는 다운로드만.
        var editable = (mode !== 'V') && (rec.get('EDITABLE_YN') === 'Y');
        filePanel.setEditable(editable);
        filePanel.setNpNo(me.curNpNo);

        // 조회모드 : 저장 경로를 아예 없애고 전 필드를 읽기전용으로 만든다.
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

    /* 저장/첨부 변경 후 목록을 새로 읽기 위한 콜백. 컨트롤러가 넣어준다. */
    onSaved: Ext.emptyFn,

    doSave: function (submitAfter) {
        var me = this;
        var form = me.down('#mainForm');

        if (!form.isValid()) {
            Ext.Msg.alert('확인', '필수 항목을 입력해 주세요.');
            return;
        }

        var v = form.getForm().getValues();
        var isNew = !me.curNpNo;

        var numStr = function (x) {
            return (x === null || x === undefined || x === '') ? '' : String(x);
        };

        var params = {
            V_TYPE: isNew ? 'I' : 'U',
            V_PROD_NM: v.PROD_NM || '',
            V_CAT_CD: v.CAT_CD || '',
            V_MAKER: v.MAKER || '',
            V_ORIGIN: v.ORIGIN || '',
            V_MODEL_NO: v.MODEL_NO || '',
            V_UNIT_PRC: numStr(v.UNIT_PRC),
            V_CURR_CD: (v.CURR_CD || '').toUpperCase(),
            V_MOQ: numStr(v.MOQ),
            V_UOM: v.UOM || '',
            V_LEAD_TIME: numStr(v.LEAD_TIME),
            V_PROD_DESC: v.PROD_DESC || '',
            V_APPLY_DESC: v.APPLY_DESC || '',
            V_REMARK: v.REMARK || ''
        };

        if (!isNew) {
            params.V_NP_NO = me.curNpNo;
            params.V_VER_TOKEN = me.verToken || '';
        }

        HubUtil.action({
            url: 'sql/HUB_NP_PROP.jsp',
            params: params,
            mask: me,
            successMsg: false,
            success: function (res) {
                /*
                 * 저장으로 UPDT_DT 가 바뀌었다. 창을 닫지 않으므로 다음 저장에 이전 토큰을
                 * 그대로 보내면 자기 자신 때문에 충돌로 잡힌다. 토큰을 비워 검사를 생략한다.
                 * (프로시저는 토큰이 비면 낙관적 락 검사를 하지 않는다)
                 */
                me.verToken = '';

                if (isNew) {
                    me.curNpNo = res.outNo;
                    form.getForm().setValues({ NP_NO_DISP: me.curNpNo });
                    me.setTitle('신규 제품 제안 수정 - ' + me.curNpNo);
                    me.down('#filePanel').setNpNo(me.curNpNo);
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
        if (!me.curNpNo) { return; }

        var cnt = me.down('#filePanel').fileStore.getCount();

        HubUtil.action({
            url: 'sql/HUB_NP_PROP.jsp',
            confirm: '[' + me.curNpNo + '] 을(를) 구매팀에 제출하시겠습니까?<br>' +
                     '<span style="color:#74819a">제출 후에는 내용과 첨부를 변경할 수 없습니다.' +
                     (cnt === 0 ? '<br><b style="color:#d33a3a">첨부서류(MSDS / TDS / COA)가 없습니다.</b>' : '') +
                     '</span>',
            mask: me,
            params: { V_TYPE: 'SUBMIT', V_NP_NO: me.curNpNo },
            success: function () {
                me.onSaved();
                me.close();
            },
            failure: function () {
                // 저장은 됐고 제출만 실패한 상태. 목록을 갱신해 실제 상태를 보여준다.
                me.onSaved();
            }
        });
    }
});
