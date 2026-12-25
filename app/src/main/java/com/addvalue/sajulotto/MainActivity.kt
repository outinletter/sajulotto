package com.addvalue.sajulotto

import android.annotation.SuppressLint
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.webkit.JavascriptInterface
import android.webkit.WebChromeClient
import android.webkit.WebView
import android.webkit.WebViewClient
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.Scaffold
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.viewinterop.AndroidView
import com.addvalue.sajulotto.ui.theme.SajuLottoTheme
import com.addvalue.sajulotto.BuildConfig
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import org.json.JSONObject
import java.io.OutputStreamWriter
import java.net.HttpURLConnection
import java.net.URL

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        setContent {
            SajuLottoTheme {
                Scaffold(modifier = Modifier.fillMaxSize()) { innerPadding ->
                    WebViewScreen(
                        modifier = Modifier.padding(innerPadding)
                    )
                }
            }
        }
    }
}

@SuppressLint("SetJavaScriptEnabled")
@Composable
fun WebViewScreen(modifier: Modifier = Modifier) {
    AndroidView(
        modifier = modifier.fillMaxSize(),
        factory = { context ->
            WebView(context).apply {
                settings.apply {
                    javaScriptEnabled = true
                    domStorageEnabled = true
                    loadWithOverviewMode = true
                    useWideViewPort = true
                    builtInZoomControls = false
                    displayZoomControls = false
                    setSupportZoom(false)
                    defaultTextEncodingName = "UTF-8"
                }
                webViewClient = WebViewClient()
                webChromeClient = WebChromeClient()
                addJavascriptInterface(SajuBridge(this), "AndroidBridge")
                loadUrl("file:///android_asset/index.html")
            }
        }
    )
}

class SajuBridge(private val webView: WebView) {

    private val workerUrl = BuildConfig.WORKER_URL

    @JavascriptInterface
    fun requestDeepSeekAI(prompt: String, callbackName: String) {
        CoroutineScope(Dispatchers.IO).launch {
            val result = try {
                callWorkerAPI(prompt)
            } catch (e: Exception) {
                "Error: ${e.message}"
            }
            withContext(Dispatchers.Main) {
                val quotedResult = JSONObject.quote(result)
                webView.evaluateJavascript("javascript:$callbackName($quotedResult)", null)
            }
        }
    }

    @JavascriptInterface
    fun openPrivacyPolicy() {
        webView.post {
            webView.loadUrl("file:///android_asset/privacy.html")
        }
    }

    @JavascriptInterface
    fun reportAIContent() {
        val subject = Uri.encode("[SajuLotto] AI 생성 결과 신고")
        val body = Uri.encode("문제가 된 AI 결과와 신고 사유를 적어주세요.\n\n신고 내용:")
        openExternalUrl("mailto:outinletter@daum.net?subject=$subject&body=$body")
    }

    private fun openExternalUrl(url: String) {
        val intent = Intent(Intent.ACTION_VIEW, Uri.parse(url))
        webView.context.startActivity(intent)
    }

    private fun callWorkerAPI(prompt: String): String {
        if (workerUrl.contains("your-worker-name")) {
            return "Cloudflare Worker URL이 설정되지 않았습니다. local.properties에서 WORKER_URL을 설정해주세요."
        }

        val url = URL(workerUrl)
        val conn = url.openConnection() as HttpURLConnection
        conn.requestMethod = "POST"
        conn.setRequestProperty("Content-Type", "application/json")
        conn.doOutput = true

        val jsonBody = JSONObject().apply {
            put("prompt", prompt)
        }

        OutputStreamWriter(conn.outputStream).use { it.write(jsonBody.toString()) }

        return if (conn.responseCode == 200) {
            val response = conn.inputStream.bufferedReader().use { it.readText() }
            val jsonResponse = JSONObject(response)
            if (jsonResponse.has("choices")) {
                jsonResponse.getJSONArray("choices")
                    .getJSONObject(0)
                    .getJSONObject("message")
                    .getString("content")
            } else if (jsonResponse.has("error")) {
                val errorObj = jsonResponse.getJSONObject("error")
                "AI 오류: ${errorObj.optString("message", "Unknown error")}"
            } else {
                "AI 응답 형식 오류: 'choices' 필드를 찾을 수 없습니다. (응답: $response)"
            }
        } else {
            val errorResponse = conn.errorStream?.bufferedReader()?.use { it.readText() } ?: ""
            "Worker 호출 실패: ${conn.responseCode} ${conn.responseMessage}\n$errorResponse"
        }
    }
}
