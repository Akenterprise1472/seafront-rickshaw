package com.akenterprise.rickshaw;
import android.app.Activity;
import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;
import android.speech.tts.TextToSpeech;
import android.webkit.*;
import android.view.View;
import java.io.*;
import java.nio.charset.StandardCharsets;
import java.util.Locale;

public class MainActivity extends Activity {
 private WebView web;
 private TextToSpeech tts;
 private boolean ready;
 private ValueCallback<Uri[]> picker;
 private String pendingData;
 @Override public void onCreate(Bundle state){
  super.onCreate(state);
  getWindow().getDecorView().setSystemUiVisibility(5894);
  web=new WebView(this);setContentView(web);
  WebSettings settings=web.getSettings();settings.setJavaScriptEnabled(true);settings.setDomStorageEnabled(true);settings.setSupportZoom(false);settings.setBuiltInZoomControls(false);settings.setDisplayZoomControls(false);settings.setAllowFileAccess(false);settings.setAllowContentAccess(true);settings.setMediaPlaybackRequiresUserGesture(true);
  tts=new TextToSpeech(this,new TextToSpeech.OnInitListener(){@Override public void onInit(int status){if(status==TextToSpeech.SUCCESS&&tts!=null){int lang=tts.setLanguage(new Locale("hi","IN"));if(lang<TextToSpeech.LANG_AVAILABLE)lang=tts.setLanguage(new Locale("en","IN"));ready=lang>=TextToSpeech.LANG_AVAILABLE;}}});
  web.addJavascriptInterface(new Bridge(),"RickshawNative");
  web.setWebViewClient(new WebViewClient(){
   @Override public WebResourceResponse shouldInterceptRequest(WebView view,WebResourceRequest request){
    Uri u=request.getUrl();if(!"https".equals(u.getScheme())||!"appassets.androidplatform.net".equals(u.getHost()))return new WebResourceResponse("text/plain","utf-8",new ByteArrayInputStream(new byte[0]));
    String path=u.getPath();if(path==null||!path.startsWith("/assets/"))return null;
    String file=path.substring(8);if(file.contains("..")||file.contains("/"))return null;
    String mime=file.endsWith(".js")?"text/javascript":file.endsWith(".html")?"text/html":file.endsWith(".png")?"image/png":file.endsWith(".jpg")?"image/jpeg":file.endsWith(".mp3")?"audio/mpeg":file.endsWith(".webmanifest")?"application/manifest+json":"application/octet-stream";
    try{return new WebResourceResponse(mime,"UTF-8",getAssets().open(file));}catch(IOException e){return new WebResourceResponse("text/plain","UTF-8",404,"Not found",java.util.Collections.emptyMap(),new ByteArrayInputStream(new byte[0]));}
   }
   @Override public boolean shouldOverrideUrlLoading(WebView v,WebResourceRequest r){return !"appassets.androidplatform.net".equals(r.getUrl().getHost());}
  });
  web.setWebChromeClient(new WebChromeClient(){
   @Override public boolean onShowFileChooser(WebView view,ValueCallback<Uri[]> result,FileChooserParams params){if(picker!=null)picker.onReceiveValue(null);picker=result;Intent i=new Intent(Intent.ACTION_OPEN_DOCUMENT);i.setType("*/*");i.addCategory(Intent.CATEGORY_OPENABLE);try{startActivityForResult(i,101);return true;}catch(Exception e){picker=null;result.onReceiveValue(null);return false;}}
  });
  web.loadUrl("https://appassets.androidplatform.net/assets/index.html?native=1");
 }
 public class Bridge{
  @JavascriptInterface public void speak(String words,String role){runOnUiThread(new Runnable(){@Override public void run(){if(ready&&words.length()<300){tts.setPitch("Driver".equals(role)?0.72f:"Male".equals(role)?0.92f:1.12f);tts.setSpeechRate(.94f);tts.speak(words,TextToSpeech.QUEUE_ADD,null,Long.toString(System.nanoTime()));}}});}
  @JavascriptInterface public void exportSave(String name,String data){if(data.length()>1000000)return;runOnUiThread(new Runnable(){@Override public void run(){pendingData=data;Intent i=new Intent(Intent.ACTION_CREATE_DOCUMENT);i.setType("application/json");i.addCategory(Intent.CATEGORY_OPENABLE);i.putExtra(Intent.EXTRA_TITLE,name);startActivityForResult(i,102);}});}
 }
 @Override protected void onActivityResult(int request,int result,Intent data){super.onActivityResult(request,result,data);if(request==101&&picker!=null){picker.onReceiveValue(result==RESULT_OK&&data!=null?new Uri[]{data.getData()}:null);picker=null;}if(request==102&&result==RESULT_OK&&data!=null&&pendingData!=null){try(OutputStream out=getContentResolver().openOutputStream(data.getData())){if(out!=null)out.write(pendingData.getBytes(StandardCharsets.UTF_8));}catch(IOException e){}finally{pendingData=null;}}}
 @Override protected void onPause(){if(web!=null){web.evaluateJavascript("window.saveLocalProgress?.()",null);web.onPause();}super.onPause();}
 @Override protected void onResume(){super.onResume();if(web!=null)web.onResume();getWindow().getDecorView().setSystemUiVisibility(5894);}
 @Override protected void onDestroy(){if(tts!=null)tts.shutdown();if(web!=null)web.destroy();super.onDestroy();}
}
