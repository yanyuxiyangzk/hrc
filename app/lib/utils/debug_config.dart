import 'package:flutter/rendering.dart';
import 'package:flutter/material.dart';

/// 调试配置类，用于控制Flutter调试模式下的各种可视化标记
class DebugConfig {
  /// 禁用所有调试渲染标记
  static void disableAllDebugMarkers() {
    // 禁用渲染边界标记
    debugPaintSizeEnabled = false;
    
    // 禁用基线标记
    debugPaintBaselinesEnabled = false;
    
    // 禁用图层边界标记
    debugPaintLayerBordersEnabled = false;
    
    // 禁用性能覆盖层
    debugPaintPointersEnabled = false;
  }
}