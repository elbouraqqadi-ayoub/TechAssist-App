package com.techassist.service;

import com.google.firebase.messaging.*;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.util.UUID;

@Service
@Slf4j
public class NotificationService {

    public void envoyerNotification(String fcmToken, String titre, String corps) {
        try {
            Message message = Message.builder()
                    .setNotification(Notification.builder()
                            .setTitle(titre)
                            .setBody(corps)
                            .build())
                    .setToken(fcmToken)
                    .build();

            String reponse = FirebaseMessaging.getInstance().send(message);
            log.info("Notification FCM envoyée : {}", reponse);
        } catch (FirebaseMessagingException e) {
            log.error("Erreur FCM : {}", e.getMessage());
        } catch (Exception e) {
            log.warn("Firebase non disponible, notification ignorée : {}", e.getMessage());
        }
    }

    public void notifierNouvelledemande(String fcmTokenTechnicien, UUID demandeId) {
        envoyerNotification(
                fcmTokenTechnicien,
                "Nouvelle demande disponible !",
                "Un client a besoin d'assistance. Acceptez rapidement."
        );
    }

    public void notifierDemandeAcceptee(String fcmTokenClient, String nomTechnicien) {
        envoyerNotification(
                fcmTokenClient,
                "Demande acceptée !",
                "Le technicien " + nomTechnicien + " arrive bientôt."
        );
    }

    public void notifierInterventionTerminee(String fcmTokenClient) {
        envoyerNotification(
                fcmTokenClient,
                "Intervention terminée",
                "Veuillez confirmer la réalisation et évaluer le technicien."
        );
    }
}
