// 高级量化面板EA 常量与类型定义：颜色、尺寸、控件名、枚举
#ifndef __EA_DEFINES_MQH__
#define __EA_DEFINES_MQH__
// 面板基础尺寸与位置：宽高按行高推算，改字号或行数只需同步这里
#define PANEL_X            20
#define PANEL_Y            20
#define PANEL_W            420
#define PANEL_H            360
#define PANEL_ROW_H        26
#define PANEL_TITLE_H      35
// 面板缩放：DPI 由 TerminalInfoInteger(TERMINAL_SCREEN_DPI) 自动换算，不再手动填百分比
// 整体缩放百分比：100=原始大小，大于100放大，小于100缩小；位置、宽高、字号一起变
input int uiScalePct_整体缩放百分比 = 50;
//#define UI_SCALE_BASE      96.0
#define PANEL_MAGIC        20261202
#define PANEL_SLIPPAGE     30
#define PANEL_LOG_MAX      4
#define PANEL_CTRL_MAX     48
#define PANEL_REFRESH_OPS  8
// 面板配色
#define PANEL_CLR_BG       C'26,30,36'
#define PANEL_CLR_BAR      C'38,44,54'
#define PANEL_CLR_TXT      C'226,232,240'
#define PANEL_CLR_TXT2     C'148,163,184'
#define PANEL_CLR_LINE     C'58,66,78'
#define PANEL_CLR_BUY      C'34,120,86'
#define PANEL_CLR_SELL     C'150,56,56'
#define PANEL_CLR_NEUTRAL  C'70,86,110'
#define PANEL_CLR_WARN     C'196,124,44'
// 面板字体
#define PANEL_FONT         "Microsoft YaHei"
input int  UI_FontSize_基准字号 = 5;
input int  UI_TitleFontSize_标题字号 = 6;
// 控件名称常量
#define CTRL_BAR           "pnl_bar"
#define CTRL_BG            "pnl_bg"
#define CTRL_TITLE         "pnl_title"
#define CTRL_ROLL          "pnl_btn_roll"
#define CTRL_SYMBOL        "pnl_symbol"
#define CTRL_EQUITY        "pnl_equity"
#define CTRL_SIGNAL        "pnl_signal"
#define CTRL_STRENGTH      "pnl_strength"
#define CTRL_LOTS_LABEL    "pnl_lots_label"
#define CTRL_LOTS_EDIT     "pnl_lots_edit"
#define CTRL_BTN_BUY       "pnl_btn_buy"
#define CTRL_BTN_SELL      "pnl_btn_sell"
#define CTRL_BTN_CLOSE     "pnl_btn_close"
#define CTRL_POS           "pnl_pos"
#define CTRL_RISK          "pnl_risk"
#define CTRL_LOG1          "pnl_log1"
#define CTRL_LOG2          "pnl_log2"
#define CTRL_LOG3          "pnl_log3"
#define CTRL_LOG4          "pnl_log4"
// 信号类型枚举：新增信号只需在此追加并补 switch 分支
enum ENUM_SIGNAL_TYPE
  {
   SIG_MA = 0,
   SIG_RSI = 1,
   SIG_ATR = 2
  };
// 面板命令枚举：界面只产出命令，不直接下单
enum ENUM_EA_CMD
  {
   CMD_NONE = 0,
   CMD_BTN_BUY = 1,
   CMD_BTN_SELL = 2,
   CMD_BTN_CLOSE = 3,
   CMD_BTN_ROLL = 4
  };
// 图形对象类型枚举
enum ENUM_CTRL_TYPE
  {
   CTRL_RECT = 0,
   CTRL_LABEL = 1,
   CTRL_BUTTON = 2,
   CTRL_EDIT = 3
  };
// 周期名称：把周期常量转成可读文字
string EA_PeriodName()
  {
   switch(Period())
     {
      case PERIOD_M1:  return("M1");
      case PERIOD_M5:  return("M5");
      case PERIOD_M15: return("M15");
      case PERIOD_M30: return("M30");
      case PERIOD_H1:  return("H1");
      case PERIOD_H4:  return("H4");
      case PERIOD_D1:  return("D1");
      case PERIOD_W1:  return("W1");
      case PERIOD_MN1: return("MN1");
     }
   return("当前周期");
  }
#endif
// 文件结束：EA_Defines
