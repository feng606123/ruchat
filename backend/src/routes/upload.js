const express = require('express');
const path = require('path');
const fs = require('fs');
const db = require('../database');
const router = express.Router();

// 上传目录
const uploadDir = path.join(__dirname, '../../public/uploads');
if (!fs.existsSync(uploadDir)) {
  fs.mkdirSync(uploadDir, { recursive: true });
}

// 上传图片 (Base64)
router.post('/upload-image', (req, res) => {
  try {
    const { imageData, userId } = req.body;

    if (!imageData || !userId) {
      return res.status(400).json({
        success: false,
        message: '缺少必要参数'
      });
    }

    // 解码 Base64
    const base64Data = imageData.replace(/^data:image\/\w+;base64,/, '');
    const buffer = Buffer.from(base64Data, 'base64');

    // 生成文件名
    const filename = `img_${Date.now()}_${Math.random().toString(36).substr(2, 9)}.png`;
    const filepath = path.join(uploadDir, filename);

    // 保存文件
    fs.writeFileSync(filepath, buffer);

    // 返回 URL
    const imageUrl = `/uploads/${filename}`;

    res.json({
      success: true,
      message: '图片上传成功',
      data: {
        url: imageUrl,
        filename: filename
      }
    });
  } catch (error) {
    console.error('上传图片错误:', error);
    res.status(500).json({
      success: false,
      message: '服务器错误'
    });
  }
});

// 上传语音 (Base64)
router.post('/upload-voice', (req, res) => {
  try {
    const { voiceData, userId, duration } = req.body;

    if (!voiceData || !userId) {
      return res.status(400).json({
        success: false,
        message: '缺少必要参数'
      });
    }

    // 解码 Base64
    const base64Data = voiceData.replace(/^data:audio\/\w+;base64,/, '');
    const buffer = Buffer.from(base64Data, 'base64');

    // 生成文件名
    const filename = `voice_${Date.now()}_${Math.random().toString(36).substr(2, 9)}.m4a`;
    const filepath = path.join(uploadDir, filename);

    // 保存文件
    fs.writeFileSync(filepath, buffer);

    // 返回 URL
    const voiceUrl = `/uploads/${filename}`;

    res.json({
      success: true,
      message: '语音上传成功',
      data: {
        url: voiceUrl,
        filename: filename,
        duration: duration || 0
      }
    });
  } catch (error) {
    console.error('上传语音错误:', error);
    res.status(500).json({
      success: false,
      message: '服务器错误'
    });
  }
});

// 提供静态文件
router.use('/uploads', express.static(uploadDir));

module.exports = router;
