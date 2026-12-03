// 信号层：只判断方向，不操作界面、不下单
#ifndef __EA_SIGNALS_MQH__
#define __EA_SIGNALS_MQH__
#include "EA_Defines.mqh"
// 均线交叉信号：返回 1 多头 0 无信号 -1 空头
int Stg_SignalMA(const int shiftK线偏移,const double fastPeriod_快线周期,const double slowPeriod_慢线周期)
  {
   int fast_快线周期 = (int)MathMax(1,fastPeriod_快线周期);
   int slow_慢线周期 = (int)MathMax(2,slowPeriod_慢线周期);
   double fastNow_当前快线 = iMA(Symbol(),0,fast_快线周期,0,MODE_EMA,PRICE_CLOSE,shiftK线偏移);
   double fastPrev_前根快线 = iMA(Symbol(),0,fast_快线周期,0,MODE_EMA,PRICE_CLOSE,shiftK线偏移+1);
   double slowNow_当前慢线 = iMA(Symbol(),0,slow_慢线周期,0,MODE_EMA,PRICE_CLOSE,shiftK线偏移);
   double slowPrev_前根慢线 = iMA(Symbol(),0,slow_慢线周期,0,MODE_EMA,PRICE_CLOSE,shiftK线偏移+1);
   if(fastNow_当前快线<=0 || slowNow_当前慢线<=0)
      return(0);
   if(fastPrev_前根快线<slowPrev_前根慢线 && fastNow_当前快线>slowNow_当前慢线)
      return(1);
   if(fastPrev_前根快线>slowPrev_前根慢线 && fastNow_当前快线<slowNow_当前慢线)
      return(-1);
   return(0);
  }
// 相对强弱信号：返回 1 超卖回升 0 无信号 -1 超买回落
int Stg_SignalRSI(const int shiftK线偏移,const double rsiPeriod_强弱周期,const double rsiLevel_强弱阈值)
  {
   int period_强弱周期 = (int)MathMax(2,rsiPeriod_强弱周期);
   double rsiNow_当前强弱 = iRSI(Symbol(),0,period_强弱周期,PRICE_CLOSE,shiftK线偏移);
   double rsiPrev_前根强弱 = iRSI(Symbol(),0,period_强弱周期,PRICE_CLOSE,shiftK线偏移+1);
   if(rsiNow_当前强弱<=0)
      return(0);
   double low_低位阈值 = 50.0-rsiLevel_强弱阈值*0.5;
   double high_高位阈值 = 50.0+rsiLevel_强弱阈值*0.5;
   if(rsiPrev_前根强弱<low_低位阈值 && rsiNow_当前强弱>=low_低位阈值)
      return(1);
   if(rsiPrev_前根强弱>high_高位阈值 && rsiNow_当前强弱<=high_高位阈值)
      return(-1);
   return(0);
  }
// 波动突破信号：返回 1 向上突破 0 无信号 -1 向下突破
int Stg_SignalATR(const int shiftK线偏移,const double atrPeriod_波动周期,const double atrMulti_波动倍数)
  {
   int period_波动周期 = (int)MathMax(2,atrPeriod_波动周期);
   double atr_当前波动 = iATR(Symbol(),0,period_波动周期,shiftK线偏移);
   double close_当前收盘 = iClose(Symbol(),0,shiftK线偏移);
   double closePrev_前根收盘 = iClose(Symbol(),0,shiftK线偏移+1);
   if(atr_当前波动<=0 || close_当前收盘<=0)
      return(0);
   double band_波动带宽 = atr_当前波动*atrMulti_波动倍数;
   if(close_当前收盘>closePrev_前根收盘+band_波动带宽)
      return(1);
   if(close_当前收盘<closePrev_前根收盘-band_波动带宽)
      return(-1);
   return(0);
  }
// 信号总入口：新增信号只需在此加一行 case
int Stg_Dispatch(const ENUM_SIGNAL_TYPE type_信号类型,const int shiftK线偏移,const double param1_参数一,const double param2_参数二)
  {
   switch(type_信号类型)
     {
      case SIG_MA:
         return(Stg_SignalMA(shiftK线偏移,param1_参数一,param2_参数二));
      case SIG_RSI:
         return(Stg_SignalRSI(shiftK线偏移,param1_参数一,param2_参数二));
      case SIG_ATR:
         return(Stg_SignalATR(shiftK线偏移,param1_参数一,param2_参数二));
     }
   return(0);
  }
// 信号强度：三套信号投票一致度，返回 0 到 100
int Stg_Strength()
  {
   int voteMA_均线票 = Stg_SignalMA(1,8,21);
   int voteRSI_强弱票 = Stg_SignalRSI(1,14,30);
   int voteATR_波动票 = Stg_SignalATR(1,14,1.2);
   int sum_合计 = voteMA_均线票+voteRSI_强弱票+voteATR_波动票;
   if(sum_合计>=2)
      return(60+sum_合计*13);
   if(sum_合计<=-2)
      return(60+(-sum_合计)*13);
   return((int)(35+MathAbs(sum_合计)*8));
  }
#endif
// 文件结束：EA_Signals
