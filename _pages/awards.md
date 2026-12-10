---
permalink: /awards/
layout: single
title: "Awards"
author_profile: false
---

{% for section in site.data.awards %}
{% assign heading = section[0] | capitalize %}
<section{% if section[0] == "competitions" %} class="awards-competitions"{% endif %} aria-labelledby="{{ section[0] }}">
  <h2 id="{{ section[0] }}">{{ heading }}</h2>

  <ul class="readings-list" data-paginate>
    {% for award in section[1] %}
    <li class="reading-item">
      <span class="reading-meta">{{ award.date | escape }} &middot; {{ award.school | escape }}</span>
      {% if award.featured %}
      <strong>{{ award.title | escape }}</strong>
      {% else %}
      {{ award.title | escape }}
      {% endif %}
    </li>
    {% endfor %}
  </ul>
  <nav class="holder" aria-label="{{ heading }} pagination" hidden></nav>
</section>

{% unless forloop.last %}<hr />{% endunless %}
{% endfor %}

<script defer src="{{ '/assets/js/section-paginator.js' | relative_url }}"></script>
