package com.dhilip.textclassifier1

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.tooling.preview.Preview
import com.dhilip.TransactionClassifier.TransactionClassifier
import com.dhilip.textclassifier1.ui.theme.TextClassifier1Theme

class MainActivity : ComponentActivity() {
    private lateinit var classifier: TransactionClassifier
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        setContent {
            TextClassifier1Theme {
                Scaffold(modifier = Modifier.fillMaxSize()) { innerPadding ->
                    Greeting(
                        name = "Android",
                        modifier = Modifier.padding(innerPadding)
                    )
                }
            }
        }
        classifier = TransactionClassifier(this)
        testClassification()
    }
    private fun testClassification() {
        val result = classifier.classify("night bar - chf 25.00")
        println("Result: -> $result\n")
    }
}

@Composable
fun Greeting(name: String, modifier: Modifier = Modifier) {
    Text(
        text = "Hello $name!",
        modifier = modifier
    )
}

@Preview(showBackground = true)
@Composable
fun GreetingPreview() {
    TextClassifier1Theme {
        Greeting("Android")
    }
}