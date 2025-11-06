package com.familyhub.controller;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;

/**
 * Home Controller
 * Handles main application pages
 */
@Controller
@RequiredArgsConstructor
@Slf4j
public class HomeController {

    @GetMapping("/feed")
    public String feed(@AuthenticationPrincipal UserDetails userDetails, Model model) {
        if (userDetails != null) {
            model.addAttribute("username", userDetails.getUsername());
        }
        return "feed/index";
    }

    @GetMapping("/albums")
    public String albums(Model model) {
        return "albums/index";
    }

    @GetMapping("/ledger")
    public String ledger(Model model) {
        return "ledger/index";
    }

    @GetMapping("/events")
    public String events(Model model) {
        return "events/index";
    }

    @GetMapping("/assets")
    public String assets(Model model) {
        return "assets/index";
    }

}
