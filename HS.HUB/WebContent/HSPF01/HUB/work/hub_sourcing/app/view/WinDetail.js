/*
 * 소싱요청 등록/수정 팝업
 *
 *   id 대신 name + form.getValues() 를 쓴다.
 *   전역 id 를 쓰면 팝업을 두 번 열었을 때 컴포넌트 id 가 충돌하고,
 *   닫기 타이밍에 따라 이전 팝업의 필드를 잡는 사고가 난다.
 *
 *   저장 로직을 창 안에 두어 화면 어디서 열어도 같은 규칙으로 동작하게 한다.
 */
Ext.define('HUB_SOURCING.view.WinDetail', {
    extend: 'Ext.window.Window',
    alias: 'widget.windetail',

    requires: [
        'Ext.form.Panel',
        'Ext.form.FieldSet',
        'Ext.form.FieldContainer',
        'Ext.form.field.Text',
        'Ext.form.field.TextArea',
        'Ext.form.field.Number',
        'Ext.form.field.Date',
        'Ext.form.field.ComboBox',
        'Ext.form.field.Display'
    ],

    cls: 'hub-win',
    title: '소싱요청',
    modal: true,
    width: 820,
    minWidth: 640,
    maxHeight: 720,
    layout: 'fit',
    scrollable: true,
    closeAction: 'destroy',

    config: {
        /* 'I' 신규 / 'U' 수정 / 'V' 조회전용 */
        mode: 'I',
        record: null
    },

    initComponent: function () {
        var me = this;

        me.items = [{
            xtype: 'form',
            reference: 'detailForm',
            bodyPadding: 14,
            scrollable: true,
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
                                    name: 'SRC_NO_DISP',
                                    fieldLabel: '요청번호',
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
                                    value: HubUtil.badge('임시저장', 'b-normal')
                                }
                            ]
                        },
                        {
                            xtype: 'textfield',
                            name: 'TITLE',
                            fieldLabel: '제목',
                            cls: 'hub-required',
                            allowBlank: false,
                            maxLength: 200,
                            enforceMaxLength: true,
                            emptyText: '무엇을 소싱해야 하는지 한 줄로 적어주세요'
                        },
                        {
                            /*
                             * 긴급도 콤보가 빠지면서 이 줄에는 품목그룹만 남았다.
                             * fieldset 이 vbox align:stretch 라 바로 넣으면 폭 전체로
                             * 늘어난다. 콤보 폭을 유지하려고 fieldcontainer 로 감싼다.
                             */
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
                    title: '요청 품목',
                    layout: { type: 'vbox', align: 'stretch' },
                    items: [
                        {
                            xtype: 'fieldcontainer',
                            layout: { type: 'hbox', align: 'stretch' },
                            items: [
                                {
                                    xtype: 'textfield',
                                    name: 'ITEM_CD',
                                    fieldLabel: '품목코드',
                                    labelWidth: 90,
                                    width: 300,
                                    maxLength: 50,
                                    enforceMaxLength: true
                                },
                                {
                                    xtype: 'textfield',
                                    name: 'ITEM_NM',
                                    fieldLabel: '품목명',
                                    labelWidth: 60,
                                    flex: 1,
                                    maxLength: 200,
                                    enforceMaxLength: true
                                }
                            ]
                        },
                        {
                            xtype: 'fieldcontainer',
                            layout: { type: 'hbox', align: 'stretch' },
                            items: [
                                {
                                    xtype: 'numberfield',
                                    name: 'REQ_QTY',
                                    fieldLabel: '요청수량',
                                    labelWidth: 90,
                                    width: 220,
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
                                    labelWidth: 50,
                                    width: 150,
                                    maxLength: 10,
                                    enforceMaxLength: true
                                },
                                {
                                    xtype: 'datefield',
                                    name: 'NEED_DT',
                                    fieldLabel: '필요일',
                                    labelWidth: 60,
                                    width: 200,
                                    margin: '0 0 0 20',
                                    format: 'Y-m-d'
                                }
                            ]
                        }
                    ]
                },
                {
                    xtype: 'fieldset',
                    title: '요구 사양 / 비고',
                    layout: { type: 'vbox', align: 'stretch' },
                    items: [
                        {
                            xtype: 'textarea',
                            name: 'SPEC_DESC',
                            fieldLabel: '요구사양',
                            height: 110,
                            maxLength: 2000,
                            enforceMaxLength: true,
                            emptyText: '규격, 성능 기준, 인증 요건 등'
                        },
                        {
                            xtype: 'textarea',
                            name: 'REMARK',
                            fieldLabel: '비고',
                            height: 70,
                            maxLength: 1000,
                            enforceMaxLength: true
                        }
                    ]
                },
                {
                    xtype: 'fieldset',
                    itemId: 'apprSet',
                    title: '처리 의견',
                    hidden: true,
                    layout: { type: 'vbox', align: 'stretch' },
                    items: [
                        {
                            xtype: 'textarea',
                            name: 'APPR_COMMENT',
                            fieldLabel: '구매팀 의견',
                            cls: 'hub-readonly',
                            readOnly: true,
                            height: 70
                        }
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
                text: '저장 후 승인요청',
                itemId: 'winSaveSubmitBtn',
                width: 140,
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

        var form = me.down('form');
        var rec = me.getRecord();
        var mode = me.getMode();

        if (mode === 'I' || !rec) {
            me.setTitle('소싱요청 신규등록');
            form.down('[name=TITLE]').focus(false, 200);
            return;
        }

        me.setTitle((mode === 'V' ? '소싱요청 조회 - ' : '소싱요청 수정 - ') + rec.get('SRC_NO'));

        form.getForm().setValues({
            SRC_NO_DISP: rec.get('SRC_NO'),
            STAT_DISP: HubUtil.badge(rec.get('STAT_NM'), rec.get('STAT_CLS')),
            TITLE: rec.get('TITLE'),
            CAT_CD: rec.get('CAT_CD'),
            ITEM_CD: rec.get('ITEM_CD'),
            ITEM_NM: rec.get('ITEM_NM'),
            REQ_QTY: rec.get('REQ_QTY'),
            UOM: rec.get('UOM'),
            NEED_DT: rec.get('NEED_DT'),
            SPEC_DESC: rec.get('SPEC_DESC'),
            REMARK: rec.get('REMARK'),
            APPR_COMMENT: rec.get('APPR_COMMENT')
        });

        // 반려 건은 구매팀 의견을 보여준다.
        if (rec.get('STAT_CD') === 'REJ' && rec.get('APPR_COMMENT')) {
            form.down('#apprSet').show();
        }

        // 조회모드 : 저장 경로를 아예 없애고 전 필드를 읽기전용으로 만든다.
        if (mode === 'V') {
            Ext.each([me.down('#winSaveBtn'), me.down('#winSaveSubmitBtn')], function (b) {
                if (b) { b.hide(); }
            });
            form.getForm().getFields().each(function (f) {
                f.setReadOnly(true);
                f.addCls('hub-readonly');
            });
        }
    },

    /* 저장 후 목록을 새로 읽기 위한 콜백. 컨트롤러가 넣어준다. */
    onSaved: Ext.emptyFn,

    doSave: function (submitAfter) {
        var me = this;
        var form = me.down('form');

        if (!form.isValid()) {
            Ext.Msg.alert('확인', '필수 항목을 입력해 주세요.');
            return;
        }

        var v = form.getForm().getValues();
        var isNew = (me.getMode() === 'I');
        var rec = me.getRecord();

        var params = {
            V_TYPE: isNew ? 'I' : 'U',
            V_TITLE: v.TITLE || '',
            V_CAT_CD: v.CAT_CD || '',
            V_ITEM_CD: v.ITEM_CD || '',
            V_ITEM_NM: v.ITEM_NM || '',
            V_REQ_QTY: v.REQ_QTY === null || v.REQ_QTY === undefined ? '' : String(v.REQ_QTY),
            V_UOM: v.UOM || '',
            V_NEED_DT: HubUtil.ymd(form.down('[name=NEED_DT]').getValue()),
            V_SPEC_DESC: v.SPEC_DESC || '',
            V_REMARK: v.REMARK || ''
        };

        if (!isNew) {
            params.V_SRC_NO = rec.get('SRC_NO');
            params.V_VER_TOKEN = rec.get('VER_TOKEN');
        }

        HubUtil.action({
            url: 'sql/HUB_SOURCING.jsp',
            params: params,
            mask: me,
            successMsg: false,
            success: function (res) {
                var srcNo = isNew ? res.outNo : rec.get('SRC_NO');

                if (!submitAfter) {
                    HubUtil.toast(res.message || '저장되었습니다.');
                    me.onSaved();
                    me.close();
                    return;
                }

                // 저장 직후 승인요청. 방금 쓴 값이므로 토큰 검사는 생략한다.
                HubUtil.action({
                    url: 'sql/HUB_SOURCING.jsp',
                    params: { V_TYPE: 'SUBMIT', V_SRC_NO: srcNo },
                    mask: me,
                    success: function () {
                        me.onSaved();
                        me.close();
                    },
                    failure: function () {
                        // 저장은 됐고 승인요청만 실패한 상태. 목록을 갱신해 실제 상태를 보여준다.
                        me.onSaved();
                        me.close();
                    }
                });
            }
        });
    }
});
