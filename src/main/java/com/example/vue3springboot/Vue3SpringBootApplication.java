package com.example.vue3springboot;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.cache.annotation.EnableCaching;

@SpringBootApplication
@EnableCaching
public class Vue3SpringBootApplication {

    public static void main(String[] args) {
        SpringApplication.run(Vue3SpringBootApplication.class, args);
    }

}